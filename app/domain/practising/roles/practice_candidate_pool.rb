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

require "delegate"
require "time"

module Practising
  module Roles
    # DCI Role played by Music::Tunebook during UC05 (View Suggested Tune).
    # Selects a Tune at random weighted towards older Last Practised and lower Confidence,
    # avoiding Tunes already suggested in the current SignIn unless none remain.
    class PracticeCandidatePool < SimpleDelegator
      NEVER_PRACTISED_RECENCY_WEIGHT = 30.0

      def initialize(tunebook, rng: Random.new, now: Time.now)
        super(tunebook)
        @rng = rng
        @now = now
      end

      # Returns [selected_tune, history_reset_needed]
      # Enforces OCL pre/postconditions on PracticeCandidatePool::selectWeightedTune:
      # - pre:  tunebook.tunes->notEmpty()
      # - post: tunebook.tunes->includes(result) and
      #         ((tunebook.tunes->size() > 1 and not lastSuggested.oclIsUndefined()) implies result <> lastSuggested)
      def select_weighted_tune(excluding_ids: [], last_suggested_id: excluding_ids.last)
        raise ContractError, "Precondition violated: tunebook.tunes->notEmpty()" if empty?

        excluded = excluding_ids.to_set
        unsuggested = tunes.reject { |t| excluded.include?(t.id) }

        if unsuggested.empty?
          candidates =
            if tunes.size > 1 && !last_suggested_id.nil?
              tunes.reject { |t| t.id == last_suggested_id }
            else
              tunes
            end
          candidates = tunes if candidates.empty?
          reset_needed = true
        else
          candidates = unsuggested
          reset_needed = false
        end

        selected = weighted_pick(candidates)

        if tunes.size > 1 && !last_suggested_id.nil? && selected.id == last_suggested_id
          raise ContractError, "Postcondition violated: result <> lastSuggested when Tunebook has > 1 Tune"
        end

        [ selected, reset_needed ]
      end

      def weight_for(tune)
        confidence_factor(tune.confidence) * recency_factor(tune.last_practised)
      end

      private

      def confidence_factor(confidence)
        case confidence
        when 3 then 1.0
        when 2 then 2.0
        else 3.0 # nil or 1 (lowest confidence)
        end
      end

      def recency_factor(last_practised)
        return NEVER_PRACTISED_RECENCY_WEIGHT if last_practised.nil? || last_practised.to_s.strip.empty?

        practised_time = last_practised.is_a?(Time) ? last_practised : Time.parse(last_practised.to_s)
        days = [ (@now - practised_time) / 86_400.0, 0.0 ].max
        1.0 + days
      rescue ArgumentError
        NEVER_PRACTISED_RECENCY_WEIGHT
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
