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

module Practising
  module Roles
    class PractisedTuneTest < ActiveSupport::TestCase
      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        attr_reader :last_call

        def record_practice(tunebook_id, tune_id, last_practised:, confidence:)
          @last_call = { tunebook_id: tunebook_id, tune_id: tune_id, last_practised: last_practised, confidence: confidence }
          Music::Tune.new(id: tune_id, title: "The Kesh Jig", last_practised: last_practised, confidence: confidence)
        end
      end

      setup do
        @repo = InMemoryTunebookRepository.new
        @timestamp = "2026-12-10T09:30:00Z"
      end

      test "records Last Practised and preserves existing Confidence when confidence is omitted" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig", confidence: 2)
        role = PractisedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        updated = role.record_practice(practised_at: @timestamp)

        assert_equal @timestamp, updated.last_practised
        assert_equal 2, updated.confidence
        assert_equal 2, @repo.last_call[:confidence]
      end

      test "records Last Practised and updates Confidence when confidence 1..3 is supplied" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig", confidence: 1)
        role = PractisedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        updated = role.record_practice(practised_at: @timestamp, confidence: 3)

        assert_equal @timestamp, updated.last_practised
        assert_equal 3, updated.confidence
      end

      test "enforces OCL precondition on confidence range 1..3" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PractisedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        assert_raises(Practising::ContractError) { role.record_practice(practised_at: @timestamp, confidence: 0) }
        assert_raises(Practising::ContractError) { role.record_practice(practised_at: @timestamp, confidence: 4) }
        assert_raises(Practising::ContractError) { role.record_practice(practised_at: @timestamp, confidence: "high") }
      end

      test "enforces non-empty practised_at timestamp" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PractisedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        assert_raises(Practising::ContractError) { role.record_practice(practised_at: "") }
        assert_raises(Practising::ContractError) { role.record_practice(practised_at: nil) }
      end

      test "enforces OCL postcondition when repository fails to persist updated values" do
        broken_repo = Class.new(Music::Ports::TunebookRepository) do
          def record_practice(_tunebook_id, tune_id, last_practised:, confidence:)
            Music::Tune.new(id: tune_id, title: "The Kesh Jig", last_practised: nil, confidence: confidence)
          end
        end.new

        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PractisedTune.new(tune, tunebook_id: 1, tunebook_repository: broken_repo)

        assert_raises(Practising::ContractError) { role.record_practice(practised_at: @timestamp, confidence: 2) }
      end
    end
  end
end
