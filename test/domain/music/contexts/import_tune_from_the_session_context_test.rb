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
    class ImportTuneFromTheSessionContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @sign_in = sign_in
        end

        def current
          @sign_in
        end
      end

      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        include OwnedTunebooks

        def initialize
          @tunes = []
          @next_id = 1
        end

        def add_tune(_tunebook_id, tune)
          id = @next_id
          @next_id += 1
          saved = Music::Tune.new(
            id: id,
            title: tune.title,
            key_tonic: tune.key_tonic,
            key_mode: tune.key_mode,
            tune_type: tune.tune_type,
            beats_per_bar: tune.beats_per_bar,
            beat_unit: tune.beat_unit,
            length: tune.length,
            dots: tune.dots
          )
          @tunes << saved
          saved
        end

        def count
          @tunes.size
        end
      end

      class FakeAbcParser < Music::Ports::AbcParser
        def parse(raw_abc)
          res = AbcParser::Parser.parse(raw_abc)
          if res[:ok]
            ParseResult.success(attributes: res[:attributes])
          else
            ParseResult.failure(error_code: res[:error_code].to_sym, error_message: res[:error_message])
          end
        end
      end

      setup do
        @tunebook = Music::Tunebook.new(id: 10, tunes: [])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hashed:pw")
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @tunebook_repo = InMemoryTunebookRepository.new
        @tunebook = @tunebook_repo.own(@musician, @tunebook)
        @abc_parser = FakeAbcParser.new
      end

      test "A1 rejects non-thesession.org URL without calling the catalog" do
        catalog = Class.new(Music::Ports::TheSessionCatalog) do
          def fetch_tune(_id); raise "Should not be called"; end
        end.new

        ctx = Music::Contexts::ImportTuneFromTheSessionContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          catalog: catalog,
          abc_parser: @abc_parser
        )

        result = ctx.call(url: "https://example.com/tunes/10935")
        assert_not result.success?
        assert_equal :invalid_url, result.error_code
      end

      test "A3 asks Musician to choose when Tune has multiple settings, then imports chosen setting" do
        entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
          tune_id: 1,
          name: "Cooley's",
          tune_type: "reel",
          settings: [
            Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 11, key: "Edor", meter: "4/4", abc: "|:EBBA B2 EB|B2 AB dBAG:|"),
            Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 12, key: "Gmaj", meter: "4/4", abc: "|:G2 GD EDEG|AGAB d2 Bd:|")
          ]
        )
        catalog = Class.new(Music::Ports::TheSessionCatalog) do
          define_method(:fetch_tune) { |_id| Music::Ports::TheSessionCatalog::CatalogResult.success(tune_entry: entry) }
        end.new

        ctx = Music::Contexts::ImportTuneFromTheSessionContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          catalog: catalog,
          abc_parser: @abc_parser
        )

        first = ctx.call(url: "https://thesession.org/tunes/1")
        assert first.choose_setting?
        assert_equal 2, first.tune_entry.settings.size
        assert_equal "sheet_music", first.dots_display_mode
        assert_equal 2, first.setting_options.size
        assert_equal 11, first.setting_options.first.setting_id
        assert_equal "Edor", first.setting_options.first.label
        assert_equal "|:EBBA B2 EB|B2 AB dBAG:|", first.setting_options.first.raw_abc
        assert_includes first.setting_options.first.renderable_abc, "K:Edor"
        assert_includes first.setting_options.first.renderable_abc, "M:4/4"
        assert_equal 0, @tunebook_repo.count

        second = ctx.call(url: "https://thesession.org/tunes/1", setting_id: 12)
        assert second.success?
        assert_equal "Cooley's", second.tune.title
        assert_equal "G", second.tune.key_tonic
        assert_equal "major", second.tune.key_mode
        assert_equal 1, @tunebook_repo.count
      end

      test "A3 reports raw ABC Notation display mode when Musician prefers abc" do
        abc_musician = Authentication::Musician.new(
          id: 2,
          username: "piper",
          credentials: "hashed:pw",
          dots_display_mode: "abc"
        )
        @tunebook_repo.own(abc_musician, @tunebook)
        sign_in = Authentication::SignIn.new(id: "si-2", musician: abc_musician)
        entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
          tune_id: 1,
          name: "Cooley's",
          tune_type: "reel",
          settings: [
            Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 11, key: nil, meter: "4/4", abc: "|:EBBA B2 EB|!B2 AB dBAG:|"),
            Music::Ports::TheSessionCatalog::SettingEntry.new(setting_id: 12, key: "Gmaj", meter: "4/4", abc: "|:G2 GD EDEG|AGAB d2 Bd:|")
          ]
        )
        catalog = Class.new(Music::Ports::TheSessionCatalog) do
          define_method(:fetch_tune) { |_id| Music::Ports::TheSessionCatalog::CatalogResult.success(tune_entry: entry) }
        end.new

        ctx = Music::Contexts::ImportTuneFromTheSessionContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: @tunebook_repo,
          catalog: catalog,
          abc_parser: @abc_parser
        )

        result = ctx.call(url: "https://thesession.org/tunes/1")
        assert result.choose_setting?
        assert_equal "abc", result.dots_display_mode
        assert_equal "Setting 11", result.setting_options.first.label
        assert_equal "|:EBBA B2 EB|!B2 AB dBAG:|", result.setting_options.first.raw_abc
        assert_includes result.setting_options.first.renderable_abc, "|:EBBA B2 EB|\nB2 AB dBAG:|"
      end

      test "enforces UC13 OCL precondition when Musician is not signed in" do
        catalog = Class.new(Music::Ports::TheSessionCatalog) do
          def fetch_tune(_id); raise "Should not be called"; end
        end.new

        ctx = Music::Contexts::ImportTuneFromTheSessionContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          catalog: catalog,
          abc_parser: @abc_parser
        )

        assert_raises(Music::ContractError) do
          ctx.call(url: "https://thesession.org/tunes/10935")
        end
      end
    end
  end
end
