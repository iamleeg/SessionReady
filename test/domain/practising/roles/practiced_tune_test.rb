require "test_helper"

module Practising
  module Roles
    class PracticedTuneTest < ActiveSupport::TestCase
      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        attr_reader :last_call

        def record_practice(tunebook_id, tune_id, last_practiced:, confidence:)
          @last_call = { tunebook_id: tunebook_id, tune_id: tune_id, last_practiced: last_practiced, confidence: confidence }
          Music::Tune.new(id: tune_id, title: "The Kesh Jig", last_practiced: last_practiced, confidence: confidence)
        end
      end

      setup do
        @repo = InMemoryTunebookRepository.new
        @timestamp = "2026-12-10T09:30:00Z"
      end

      test "records Last Practiced and preserves existing Confidence when confidence is omitted" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig", confidence: 2)
        role = PracticedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        updated = role.record_practice(practiced_at: @timestamp)

        assert_equal @timestamp, updated.last_practiced
        assert_equal 2, updated.confidence
        assert_equal 2, @repo.last_call[:confidence]
      end

      test "records Last Practiced and updates Confidence when confidence 1..3 is supplied" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig", confidence: 1)
        role = PracticedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        updated = role.record_practice(practiced_at: @timestamp, confidence: 3)

        assert_equal @timestamp, updated.last_practiced
        assert_equal 3, updated.confidence
      end

      test "enforces OCL precondition on confidence range 1..3" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PracticedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: @timestamp, confidence: 0) }
        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: @timestamp, confidence: 4) }
        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: @timestamp, confidence: "high") }
      end

      test "enforces non-empty practiced_at timestamp" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PracticedTune.new(tune, tunebook_id: 1, tunebook_repository: @repo)

        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: "") }
        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: nil) }
      end

      test "enforces OCL postcondition when repository fails to persist updated values" do
        broken_repo = Class.new(Music::Ports::TunebookRepository) do
          def record_practice(_tunebook_id, tune_id, last_practiced:, confidence:)
            Music::Tune.new(id: tune_id, title: "The Kesh Jig", last_practiced: nil, confidence: confidence)
          end
        end.new

        tune = Music::Tune.new(id: 7, title: "The Kesh Jig")
        role = PracticedTune.new(tune, tunebook_id: 1, tunebook_repository: broken_repo)

        assert_raises(Practising::ContractError) { role.record_practice(practiced_at: @timestamp, confidence: 2) }
      end
    end
  end
end
