require "delegate"
require "time"

module Practising
  module Roles
    # DCI Role played by Music::Tunebook during UC05 (View Suggested Tune).
    # Selects a Tune at random weighted towards older Last Practiced and lower Confidence,
    # avoiding Tunes already suggested in the current SignIn unless none remain.
    class PracticeCandidatePool < SimpleDelegator
      NEVER_PRACTICED_RECENCY_WEIGHT = 30.0

      def initialize(tunebook, rng: Random.new, now: Time.now)
        super(tunebook)
        @rng = rng
        @now = now
      end

      # Returns [selected_tune, history_reset_needed]
      def select_weighted_tune(excluding_ids: [])
        raise ContractError, "Cannot select a Tune from an empty Tunebook" if empty?

        excluded = excluding_ids.to_set
        unsuggested = tunes.reject { |t| excluded.include?(t.id) }

        if unsuggested.empty?
          candidates = tunes
          reset_needed = true
        else
          candidates = unsuggested
          reset_needed = false
        end

        [ weighted_pick(candidates), reset_needed ]
      end

      def weight_for(tune)
        confidence_factor(tune.confidence) * recency_factor(tune.last_practiced)
      end

      private

      def confidence_factor(confidence)
        case confidence
        when 3 then 1.0
        when 2 then 2.0
        else 3.0 # nil or 1 (lowest confidence)
        end
      end

      def recency_factor(last_practiced)
        return NEVER_PRACTICED_RECENCY_WEIGHT if last_practiced.nil? || last_practiced.to_s.strip.empty?

        practiced_time = last_practiced.is_a?(Time) ? last_practiced : Time.parse(last_practiced.to_s)
        days = [ (@now - practiced_time) / 86_400.0, 0.0 ].max
        1.0 + days
      rescue ArgumentError
        NEVER_PRACTICED_RECENCY_WEIGHT
      end

      def weighted_pick(candidates)
        weights = candidates.map { |t| weight_for(t) }
        total = weights.sum
        threshold = @rng.rand * total

        cumulative = 0.0
        candidates.each_with_index do |tune, idx|
          cumulative += weights[idx]
          return tune if threshold < cumulative
        end

        candidates.last
      end
    end
  end
end
