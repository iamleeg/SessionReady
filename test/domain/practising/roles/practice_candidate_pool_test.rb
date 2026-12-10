require "test_helper"

module Practising
  module Roles
    class PracticeCandidatePoolTest < ActiveSupport::TestCase
      setup do
        @now = Time.utc(2026, 12, 9, 12, 0, 0)
      end

      test "raises ContractError when selecting from an empty Tunebook" do
        empty_tunebook = Music::Tunebook.new(id: 1, tunes: [])
        pool = PracticeCandidatePool.new(empty_tunebook, now: @now)

        assert_raises(Practising::ContractError) do
          pool.select_weighted_tune
        end
      end

      test "weights never-practised and older Tunes higher than recently practised Tunes" do
        never_practised = Music::Tune.new(id: 1, title: "Never", last_practised: nil, confidence: 2)
        old_tune = Music::Tune.new(id: 2, title: "Old", last_practised: "2026-11-29T12:00:00Z", confidence: 2)
        recent_tune = Music::Tune.new(id: 3, title: "Recent", last_practised: "2026-12-09T11:00:00Z", confidence: 2)

        tunebook = Music::Tunebook.new(id: 1, tunes: [ never_practised, old_tune, recent_tune ])
        pool = PracticeCandidatePool.new(tunebook, now: @now)

        assert_operator pool.weight_for(never_practised), :>, pool.weight_for(old_tune)
        assert_operator pool.weight_for(old_tune), :>, pool.weight_for(recent_tune)
      end

      test "weights lower confidence higher than higher confidence" do
        low = Music::Tune.new(id: 1, title: "Low", last_practised: "2026-12-01T12:00:00Z", confidence: 1)
        mid = Music::Tune.new(id: 2, title: "Mid", last_practised: "2026-12-01T12:00:00Z", confidence: 2)
        high = Music::Tune.new(id: 3, title: "High", last_practised: "2026-12-01T12:00:00Z", confidence: 3)

        tunebook = Music::Tunebook.new(id: 1, tunes: [ low, mid, high ])
        pool = PracticeCandidatePool.new(tunebook, now: @now)

        assert_operator pool.weight_for(low), :>, pool.weight_for(mid)
        assert_operator pool.weight_for(mid), :>, pool.weight_for(high)
      end

      test "excludes already-suggested Tune IDs and does not request reset while unsuggested Tunes remain" do
        tune_a = Music::Tune.new(id: 1, title: "Tune A")
        tune_b = Music::Tune.new(id: 2, title: "Tune B")
        tunebook = Music::Tunebook.new(id: 1, tunes: [ tune_a, tune_b ])
        pool = PracticeCandidatePool.new(tunebook, rng: Random.new(42), now: @now)

        selected, reset_needed = pool.select_weighted_tune(excluding_ids: [ 1 ])

        assert_equal tune_b, selected
        refute reset_needed
      end

      test "resets candidate pool when all Tunes have been suggested and never repeats the last suggested Tune if Tunebook has > 1 Tune" do
        tune_a = Music::Tune.new(id: 1, title: "Tune A")
        tune_b = Music::Tune.new(id: 2, title: "Tune B")
        tunebook = Music::Tunebook.new(id: 1, tunes: [ tune_a, tune_b ])

        20.times do |seed|
          pool = PracticeCandidatePool.new(tunebook, rng: Random.new(seed), now: @now)
          selected, reset_needed = pool.select_weighted_tune(excluding_ids: [ 1, 2 ])
          assert_equal tune_a, selected, "Expected Tune A instead of repeating last suggested Tune B"
          assert reset_needed
        end
      end

      test "avoids repeating the last suggested Tune on wrap-around in a 3-Tune Tunebook" do
        tune_a = Music::Tune.new(id: 1, title: "Tune A")
        tune_b = Music::Tune.new(id: 2, title: "Tune B")
        tune_c = Music::Tune.new(id: 3, title: "Tune C")
        tunebook = Music::Tunebook.new(id: 1, tunes: [ tune_a, tune_b, tune_c ])

        50.times do |seed|
          pool = PracticeCandidatePool.new(tunebook, rng: Random.new(seed), now: @now)
          selected, reset_needed = pool.select_weighted_tune(excluding_ids: [ 1, 2, 3 ])
          assert_includes [ tune_a, tune_b ], selected
          assert_not_equal tune_c, selected
          assert reset_needed
        end
      end

      test "allows repeating the single Tune when the Tunebook contains only one Tune" do
        only_tune = Music::Tune.new(id: 1, title: "Only Tune")
        tunebook = Music::Tunebook.new(id: 1, tunes: [ only_tune ])
        pool = PracticeCandidatePool.new(tunebook, rng: Random.new(42), now: @now)

        selected, reset_needed = pool.select_weighted_tune(excluding_ids: [ 1 ])

        assert_equal only_tune, selected
        assert reset_needed
      end

      test "statistically favours older, lower-confidence Tune over recently practised high-confidence Tune" do
        rusty = Music::Tune.new(id: 1, title: "Rusty", last_practised: nil, confidence: 1)
        polished = Music::Tune.new(id: 2, title: "Polished", last_practised: "2026-12-09T12:00:00Z", confidence: 3)
        tunebook = Music::Tunebook.new(id: 1, tunes: [ rusty, polished ])
        pool = PracticeCandidatePool.new(tunebook, rng: Random.new(1234), now: @now)

        rusty_count = 200.times.count { pool.select_weighted_tune.first == rusty }

        assert_operator rusty_count, :>, 170
      end
    end
  end
end
