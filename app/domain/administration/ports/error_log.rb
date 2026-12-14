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
    # Every Error the system has encountered: a weekly count for each origin, kept forever, and the
    # Error Reports of the current and previous weeks (UC18 R6).
    #
    # The queries the model defines on ErrorLog in terms of its tallies (weeklyHistogram, summaries)
    # are worked out here, from the tallies an adapter supplies.
    class ErrorLog
      # Counts the Error against its origin in the week of occurred_at and keeps its Error Report.
      #   pre:  summary.size() > 0 and step.oclIsUndefined() = (origin = ErrorOrigin::unattributed)
      #   post: the tally for (origin, weekStartOf(occurredAt)) is one more; no other tally changes
      #   post: result is a new report with the given origin, step, occurredAt and summary
      # Returns the Administration::ErrorReport, with its number.
      def record(origin:, step:, occurred_at:, summary:, description:, technical_detail:)
        raise NotImplementedError
      end

      # Discards Error Reports from before the previous week; never changes a tally (R6).
      #   post: self.reports->forAll(r | r.occurredAt >= self.weekStartOf(now) - 604800)
      def prune_reports(now:)
        raise NotImplementedError
      end

      # Every Administration::ErrorTally.
      def tallies
        raise NotImplementedError
      end

      #   post: result = self.reports->select(r | r.origin = origin and r.occurredAt >= self.weekStartOf(now) - 604800)
      # Newest first (UC18 step 5).
      def recent_reports(origin:, now:)
        raise NotImplementedError
      end

      #   post: result = self.reports->any(r | r.number = number)
      # nil when there is no such report (any of an empty set is undefined).
      def report_numbered(number)
        raise NotImplementedError
      end

      # One bar for every week from the first week with an Error to the current week (R5), oldest first.
      #   pre:  self.tallies->forAll(t | t.weekStart <= self.weekStartOf(now))
      #   post: result->forAll(w | w.errorCount = self.tallies->select(t | t.weekStart = w.weekStart)->collect(t | t.count)->sum())
      #   post: result->collect(w | w.weekStart)->max() = self.weekStartOf(now) and
      #         result->collect(w | w.weekStart)->min() = (if self.tallies->isEmpty() then self.weekStartOf(now)
      #                                                     else self.tallies->collect(t | t.weekStart)->min() endif)
      #   post: result->isUnique(w | w.weekStart) and
      #         result->forAll(w | w.weekStart = self.weekStartOf(now) or result->exists(v | v.weekStart = w.weekStart + 604800))
      def weekly_histogram(now:)
        current_week = Week.start_of(now)
        all_tallies = tallies
        if all_tallies.any? { |t| t.week_start > current_week }
          raise ContractError, "Precondition violated: self.tallies->forAll(t | t.weekStart <= self.weekStartOf(now))"
        end

        counts = all_tallies.group_by(&:week_start).transform_values { |ts| ts.sum(&:count) }
        week = all_tallies.map(&:week_start).min || current_week
        histogram = []
        while week <= current_week
          histogram << WeeklyErrorCount.new(week_start: week, error_count: counts.fetch(week, 0))
          week += Week::LENGTH
        end
        histogram
      end

      # One summary for every ErrorOrigin, in the order of the use cases.
      #   post: result->size() = ErrorOrigin.allInstances()->size() and
      #         ErrorOrigin.allInstances()->forAll(o | result->one(s | s.origin = o))
      #   post: result->forAll(s | s.errorCount = self.tallies->select(t | t.origin = s.origin)->collect(t | t.count)->sum() and
      #         (s.errorCount > 0 implies s.lastOccurredAt = self.tallies->select(t | t.origin = s.origin)->collect(t | t.lastOccurredAt)->max()))
      def summaries
        by_origin = tallies.group_by(&:origin)
        ErrorOrigin::VALUES.map do |origin|
          origin_tallies = by_origin.fetch(origin, [])
          UseCaseErrorSummary.new(
            origin:,
            error_count: origin_tallies.sum(&:count),
            last_occurred_at: origin_tallies.map(&:last_occurred_at).max
          )
        end
      end
    end
  end
end
