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
    class UpdateTuneContextTest < ActiveSupport::TestCase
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

        attr_reader :updated

        def update_tune(tunebook_id, tune)
          @updated = [ tunebook_id, tune ]
          tune
        end
      end

      class FakeAbcParser < Music::Ports::AbcParser
        def initialize(result)
          @result = result
        end

        def parse(_raw_abc)
          @result
        end
      end

      setup do
        @tune_a = Music::Tune.new(
          id: 1,
          title: "The Kesh Jig",
          key_tonic: "G",
          key_mode: "major",
          tune_type: "jig",
          beats_per_bar: 6,
          beat_unit: 8,
          length: 32,
          dots: "X:1\nT:The Kesh Jig\nM:6/8\nK:Gmaj\n|:G3 GAB:|",
          last_practised: "2026-12-01T10:00:00Z",
          confidence: 2
        )
        @tune_b = Music::Tune.new(id: 2, title: "Cooley's")
        @tunebook = Music::Tunebook.new(id: 5, tunes: [ @tune_a, @tune_b ])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @tunebook_repo = InMemoryTunebookRepository.new
        @tunebook = @tunebook_repo.own(@musician, @tunebook)
        @noop_parser = FakeAbcParser.new(Music::Ports::AbcParser::ParseResult.failure(error_code: "unused", error_message: "unused"))
      end

      test "enforces signed-in precondition and Tune membership precondition" do
        signed_out = UpdateTuneContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          abc_parser: @noop_parser
        )
        assert_raises(Music::ContractError) { signed_out.call(tune_id: 1, title: "New Title") }

        signed_in = UpdateTuneContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: @noop_parser
        )
        assert_raises(Music::ContractError) { signed_in.call(tune_id: 999, title: "New Title") }
      end

      test "updates Tune metadata manually and preserves Last Practised and Confidence" do
        context = UpdateTuneContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: @noop_parser
        )

        result = context.call(
          tune_id: 1,
          title: "Kesh Jig (D)",
          key_tonic: "D",
          key_mode: "major",
          tune_type: "jig",
          length: "32",
          abc_notation: ""
        )

        assert result.success?
        assert_equal "Kesh Jig (D)", result.tune.title
        assert_equal "D", result.tune.key_tonic
        assert_equal 6, result.tune.beats_per_bar
        assert_equal 8, result.tune.beat_unit
        assert_nil result.tune.dots
        assert_equal "2026-12-01T10:00:00Z", result.tune.last_practised
        assert_equal 2, result.tune.confidence
      end

      test "re-derives metadata from ABC Notation overriding manual fields while preserving practice history" do
        parser = FakeAbcParser.new(
          Music::Ports::AbcParser::ParseResult.success(
            attributes: {
              title: "The Kesh Jig",
              key_tonic: "E",
              key_mode: "dorian",
              tune_type: "reel",
              beats_per_bar: 4,
              beat_unit: 4,
              length: 32,
              dots: "X:1\nT:The Kesh Jig\nK:Edor\n|EBBA|"
            }
          )
        )
        context = UpdateTuneContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: parser
        )

        result = context.call(
          tune_id: 1,
          title: "The Kesh Jig",
          key_tonic: "C",
          key_mode: "major",
          abc_notation: "X:1\nT:The Kesh Jig\nK:Edor\n|EBBA|"
        )

        assert result.success?
        assert_equal "E", result.tune.key_tonic
        assert_equal "dorian", result.tune.key_mode
        assert_equal "reel", result.tune.tune_type
        assert_equal "2026-12-01T10:00:00Z", result.tune.last_practised
        assert_equal 2, result.tune.confidence
      end

      test "alternative flow A1 rejects duplicate Title belonging to another Tune" do
        context = UpdateTuneContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: @noop_parser
        )

        result = context.call(tune_id: 1, title: "Cooley's")

        refute result.success?
        assert_equal :duplicate_title, result.status
      end

      test "alternative flow A2 rejects malformed ABC Notation without saving" do
        parser = FakeAbcParser.new(
          Music::Ports::AbcParser::ParseResult.failure(error_code: "missing_key", error_message: "Missing K: header")
        )
        context = UpdateTuneContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: parser
        )

        result = context.call(tune_id: 1, title: "The Kesh Jig", abc_notation: "not valid abc")

        refute result.success?
        assert_equal :invalid_abc, result.status
        assert_nil @tunebook_repo.updated
      end
    end
  end
end
