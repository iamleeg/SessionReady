# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

require "test_helper"
require "support/owned_tunebooks"

module Music
  module Contexts
    class ImportTunebookFromTheSessionContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @current = sign_in
        end

        def create_for(musician)
          @current = Authentication::SignIn.new(id: 1, musician: musician)
        end

        def current
          @current
        end

        def clear
          @current = nil
        end
      end

      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        include OwnedTunebooks

        attr_reader :added, :updated

        def initialize
          @added = []
          @updated = []
          @next_id = 100
        end

        def add_tune(_tunebook_id, tune)
          @next_id += 1
          saved = Music::Tune.new(
            id: @next_id,
            title: tune.title,
            key_tonic: tune.key_tonic,
            key_mode: tune.key_mode,
            tune_type: tune.tune_type,
            beats_per_bar: tune.beats_per_bar,
            beat_unit: tune.beat_unit,
            length: tune.length,
            dots: tune.dots
          )
          @added << saved
          saved
        end

        def update_tune(_tunebook_id, tune)
          @updated << tune
          tune
        end
      end

      class FakeCatalog < Music::Ports::TheSessionCatalog
        def initialize(member_tunebooks: {}, tunes: {})
          @member_tunebooks = member_tunebooks
          @tunes = tunes
        end

        def fetch_member_tunebook(member_id)
          @member_tunebooks.fetch(member_id) do
            TunebookResult.failure(error_code: :fetch_failed, error_message: "Not found")
          end
        end

        def fetch_tune(tune_id)
          @tunes.fetch(tune_id) do
            CatalogResult.failure(error_code: :fetch_failed, error_message: "Not found")
          end
        end
      end

      class FakeAbcParser < Music::Ports::AbcParser
        def parse(raw_abc)
          title = raw_abc[/^T:\s*(.+)$/, 1]&.strip || "Untitled"
          Music::Ports::AbcParser::ParseResult.success(
            attributes: {
              title: title,
              key_tonic: "G",
              key_mode: "major",
              tune_type: "jig",
              beats_per_bar: 6,
              beat_unit: 8,
              length: 32,
              dots: raw_abc
            }
          )
        end
      end

      setup do
        @tunebook_repo = InMemoryTunebookRepository.new
        @parser = FakeAbcParser.new
      end

      test "parses Member ID, profile URL, and tunebook URL, and rejects invalid URLs" do
        context = ImportTunebookFromTheSessionContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          catalog: FakeCatalog.new,
          abc_parser: @parser
        )

        assert_equal 56194, context.parse_member_id("56194")
        assert_equal 56194, context.parse_member_id("https://thesession.org/members/56194")
        assert_equal 56194, context.parse_member_id("https://thesession.org/members/56194/tunebook")
        assert_nil context.parse_member_id("https://example.com/members/56194/tunebook")
        assert_nil context.parse_member_id("not-an-id")
      end

      test "enforces signed-in precondition" do
        context = ImportTunebookFromTheSessionContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          catalog: FakeCatalog.new,
          abc_parser: @parser
        )

        assert_raises(Music::ContractError) { context.preview(source: "56194") }
        assert_raises(Music::ContractError) { context.import(member_id: 56194) }
      end

      test "imports new Tunes, enriches title-only Tunes preserving practice history, and skips populated duplicates" do
        title_only_tune = Music::Tune.new(id: 1, title: "Princess Royal", last_practised: "2026-12-01T10:00:00Z", confidence: 2)
        populated_tune = Music::Tune.new(id: 2, title: "Cooley's", key_tonic: "E", key_mode: "dorian", dots: "custom")
        tunebook = Music::Tunebook.new(id: 5, tunes: [ title_only_tune, populated_tune ])
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @tunebook_repo.own(musician, tunebook)
        sign_in = Authentication::SignIn.new(id: 10, musician: musician)

        catalog = FakeCatalog.new(
          member_tunebooks: {
            56194 => Music::Ports::TheSessionCatalog::TunebookResult.success(member_id: 56194, tune_ids: [ 10, 20, 30 ])
          },
          tunes: {
            10 => Music::Ports::TheSessionCatalog::CatalogResult.success(
              tune_entry: Music::Ports::TheSessionCatalog::TuneEntry.new(
                tune_id: 10, name: "Princess Royal", tune_type: "jig",
                settings: [ Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 101, key: "Gmaj", meter: "6/8", abc: "|G3|") ]
              )
            ),
            20 => Music::Ports::TheSessionCatalog::CatalogResult.success(
              tune_entry: Music::Ports::TheSessionCatalog::TuneEntry.new(
                tune_id: 20, name: "Cooley's", tune_type: "reel",
                settings: [ Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 201, key: "Edor", meter: "4/4", abc: "|EBBA|") ]
              )
            ),
            30 => Music::Ports::TheSessionCatalog::CatalogResult.success(
              tune_entry: Music::Ports::TheSessionCatalog::TuneEntry.new(
                tune_id: 30, name: "The Kesh Jig", tune_type: "jig",
                settings: [ Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 301, key: "Gmaj", meter: "6/8", abc: "|G3|") ]
              )
            )
          }
        )

        context = ImportTunebookFromTheSessionContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: @tunebook_repo,
          catalog: catalog,
          abc_parser: @parser
        )

        result = context.import(member_id: 56194)

        assert result.success?
        assert_equal 1, result.imported_count
        assert_equal 1, result.enriched_count
        assert_equal 1, result.skipped_count
        assert_equal 0, result.failed_count
        assert_equal [ "The Kesh Jig" ], @tunebook_repo.added.map(&:title)
        assert_equal [ "Princess Royal" ], @tunebook_repo.updated.map(&:title)
        assert_equal "2026-12-01T10:00:00Z", @tunebook_repo.updated.first.last_practised
        assert_equal 2, @tunebook_repo.updated.first.confidence
      end
    end
  end
end
