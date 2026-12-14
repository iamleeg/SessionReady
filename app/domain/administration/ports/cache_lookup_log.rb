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

module Administration
  module Ports
    # Every lookup of a Tune from thesession.org, counted as a Cache Hit or a Cache Miss in the week it
    # happened (UC19).
    #   inv: self.tallies->isUnique(t | t.weekStart)
    #
    # The queries the model defines on CacheLookupLog in terms of its tallies (weeklyHistogram, totals)
    # are worked out here, from the tallies an adapter supplies.
    class CacheLookupLog
      # Counts one lookup in the week of occurred_at.
      #   post: the hits of the tally for weekStartOf(occurredAt) are one more if outcome = LookupOutcome::hit,
      #         and its misses one more if outcome = LookupOutcome::miss
      #   post: self.tallies->select(t | t.weekStart <> self.weekStartOf(occurredAt)) =
      #         self.tallies@pre->select(t | t.weekStart <> self.weekStartOf(occurredAt))
      def record_lookup(outcome:, occurred_at:)
        raise NotImplementedError
      end

      # Every Administration::CacheLookupTally.
      def tallies
        raise NotImplementedError
      end

      # One bar for every week from the week of the first lookup to the current week (R6), oldest first.
      #   pre:  self.tallies->forAll(t | t.weekStart <= self.weekStartOf(now))
      #   post: result->forAll(w | w.hits = self.tallies->select(t | t.weekStart = w.weekStart)->collect(t | t.hits)->sum() and
      #                            w.misses = self.tallies->select(t | t.weekStart = w.weekStart)->collect(t | t.misses)->sum())
      #   post: result->collect(w | w.weekStart)->max() = self.weekStartOf(now) and
      #         result->collect(w | w.weekStart)->min() = (if self.tallies->isEmpty() then self.weekStartOf(now)
      #                                                     else self.tallies->collect(t | t.weekStart)->min() endif)
      #   post: result->isUnique(w | w.weekStart) and
      #         result->forAll(w | w.weekStart = self.weekStartOf(now) or result->exists(v | v.weekStart = w.weekStart + 604800))
      def weekly_histogram(now:)
        by_week = tallies.index_by(&:week_start)
        if by_week.keys.any? { |week| week > Week.start_of(now) }
          raise ContractError, "Precondition violated: self.tallies->forAll(t | t.weekStart <= self.weekStartOf(now))"
        end

        Week.through(now, by_week.keys).map do |week|
          tally = by_week[week]
          WeeklyLookupCount.new(week_start: week, hits: tally&.hits || 0, misses: tally&.misses || 0)
        end
      end

      #   post: result.hits = self.tallies->collect(t | t.hits)->sum() and
      #         result.misses = self.tallies->collect(t | t.misses)->sum()
      def totals
        all_tallies = tallies
        LookupTotals.new(hits: all_tallies.sum(&:hits), misses: all_tallies.sum(&:misses))
      end
    end
  end
end
