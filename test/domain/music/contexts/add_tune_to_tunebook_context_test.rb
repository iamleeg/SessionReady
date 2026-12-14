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
    class AddTuneToTunebookContextTest < ActiveSupport::TestCase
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
          @tunes_by_tunebook = Hash.new { |h, k| h[k] = [] }
          @next_id = 1
        end

        def add_tune(tunebook_id, tune)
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
            dots: tune.dots,
            last_practised: tune.last_practised,
            confidence: tune.confidence
          )
          @tunes_by_tunebook[tunebook_id] << saved
          saved
        end

        def tunes_for(tunebook_id)
          @tunes_by_tunebook[tunebook_id]
        end
      end

      setup do
        @tunebook = Music::Tunebook.new(id: 10, tunes: [])
        @musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:secret123"
        )
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @tunebook_repo = InMemoryTunebookRepository.new
        @tunebook_repo.own(@musician, @tunebook)
        @context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo
        )
      end

      test "basic flow adds a Tune with full enum and integer details and no Last Practised or Confidence" do
        result = @context.call(
          title: "The Kesh Jig",
          key_tonic: "G",
          key_mode: "major",
          tune_type: "jig",
          beats_per_bar: "6",
          beat_unit: "8",
          length: "32",
          dots: "G3 GAB|ABA ABd|"
        )

        assert result.success?
        assert_not_nil result.tune.id
        assert_equal "The Kesh Jig", result.tune.title
        assert_equal "G", result.tune.key_tonic
        assert_equal "major", result.tune.key_mode
        assert_equal "jig", result.tune.tune_type
        assert_equal 6, result.tune.beats_per_bar
        assert_equal 8, result.tune.beat_unit
        assert_equal 32, result.tune.length
        assert_equal "G3 GAB|ABA ABd|", result.tune.dots
        assert_nil result.tune.last_practised
        assert_nil result.tune.confidence
        assert_equal 1, @tunebook_repo.tunes_for(10).size
      end

      test "selecting a Type prepopulates default time signature when beats/unit are omitted and remembers Type" do
        result = @context.call(title: "The Butterfly", key_tonic: "E", key_mode: "minor", tune_type: "slip_jig")

        assert result.success?
        assert_equal "slip_jig", result.tune.tune_type
        assert_equal 9, result.tune.beats_per_bar
        assert_equal 8, result.tune.beat_unit
      end

      test "basic flow allows adding a Tune with only a Title" do
        result = @context.call(title: "The Banshee")

        assert result.success?
        assert_equal "The Banshee", result.tune.title
        assert_nil result.tune.key_tonic
        assert_nil result.tune.key_mode
        assert_nil result.tune.beats_per_bar
        assert_nil result.tune.length
      end

      test "alternative flow A3 rejects a duplicate Title in the Tunebook" do
        existing = Music::Tune.new(id: 1, title: "The Kesh Jig")
        tunebook = Music::Tunebook.new(id: 10, tunes: [ existing ])
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hashed:secret123")
        @tunebook_repo.own(musician, tunebook)
        sign_in = Authentication::SignIn.new(id: "si-1", musician: musician)
        context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: @tunebook_repo
        )

        result = context.call(title: "The Kesh Jig")

        assert_not result.success?
        assert_equal :duplicate_title, result.error_code
        assert_match(/already exists/i, result.error_message)
        assert_equal 0, @tunebook_repo.tunes_for(10).size
      end

      test "rejects empty Title, partial Key Signature, partial Time Signature, and invalid Length" do
        assert_equal :missing_title, @context.call(title: "   ").error_code
        assert_equal :invalid_key_signature, @context.call(title: "T1", key_tonic: "D").error_code
        assert_equal :invalid_time_signature, @context.call(title: "T1", beats_per_bar: "4").error_code
        assert_equal :invalid_length, @context.call(title: "T1", length: "0").error_code
      end

      test "enforces UC03 OCL precondition when Musician is not signed in" do
        context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Music::ContractError) do
          context.call(title: "The Kesh Jig")
        end
      end

      test "enforces UC03 OCL postcondition when a broken repository sets Last Practised or Confidence" do
        broken_repo = Class.new(InMemoryTunebookRepository) do
          def add_tune(_tunebook_id, tune)
            Music::Tune.new(id: 99, title: tune.title, last_practised: "2026-12-09", confidence: 2)
          end
        end.new
        broken_repo.own(@musician, @tunebook)

        context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: broken_repo
        )

        assert_raises(Music::ContractError) do
          context.call(title: "The Kesh Jig")
        end
      end

      test "alternative flow A2 adds a Tune derived from ABC via the AbcParser port" do
        fake_parser = Class.new(Music::Ports::AbcParser) do
          def parse(_raw_abc)
            Music::Ports::AbcParser::ParseResult.success(
              attributes: {
                title: "Cooley's",
                key_tonic: "E",
                key_mode: "dorian",
                tune_type: "reel",
                beats_per_bar: 4,
                beat_unit: 4,
                length: 32,
                dots: "T:Cooley's\nK:Edor\n|:EBBA:|"
              }
            )
          end
        end.new

        context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: fake_parser
        )

        result = context.call_from_abc(raw_abc: "T:Cooley's\nK:Edor\n|:EBBA:|")
        assert result.success?
        assert_equal "Cooley's", result.tune.title
        assert_equal "dorian", result.tune.key_mode
        assert_equal 32, result.tune.length
        assert_nil result.tune.last_practised
        assert_nil result.tune.confidence
      end

      test "alternative flow A4 returns abc_parse_failed when AbcParser rejects malformed ABC" do
        fake_parser = Class.new(Music::Ports::AbcParser) do
          def parse(_raw_abc)
            Music::Ports::AbcParser::ParseResult.failure(
              error_code: :missing_title,
              error_message: "ABC Notation could not be parsed: missing T: header."
            )
          end
        end.new

        context = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          abc_parser: fake_parser
        )

        result = context.call_from_abc(raw_abc: "bad abc")
        assert_not result.success?
        assert_equal :abc_parse_failed, result.error_code
        assert_equal 0, @tunebook_repo.tunes_for(10).size
      end
    end
  end
end
