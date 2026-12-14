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

module Administration
  # The queries the model defines on ErrorLog from its tallies (weeklyHistogram, summaries).
  class ErrorLogQueriesTest < ActiveSupport::TestCase
    SUNDAY = Time.utc(2026, 12, 13)
    NOW = SUNDAY + 3.days + 12.hours
    UC09 = "uc09_view_tunebook"
    UC13 = "uc13_import_tune_from_thesession_org"

    class TallyLog < Ports::ErrorLog
      def initialize(tallies) = @tallies = tallies
      attr_reader :tallies
    end

    def tally(origin, week_start, count, last_occurred_at = week_start + 1.hour)
      ErrorTally.new(origin:, week_start:, count:, last_occurred_at:)
    end

    def histogram(*tallies) = TallyLog.new(tallies).weekly_histogram(now: NOW)

    test "with no Errors the histogram has a single zero bar for the current week (A1)" do
      assert_equal [ WeeklyErrorCount.new(week_start: SUNDAY, error_count: 0) ], histogram
    end

    test "each bar counts every origin's Errors in its week, oldest first, ending with the current week" do
      bars = histogram(tally(UC09, SUNDAY - 7.days, 2), tally(UC13, SUNDAY - 7.days, 1), tally(UC09, SUNDAY, 4))

      assert_equal [ [ SUNDAY - 7.days, 3 ], [ SUNDAY, 4 ] ], bars.map { |w| [ w.week_start, w.error_count ] }
    end

    test "every week from the first Error has a bar, including weeks with none (R5)" do
      bars = histogram(tally(UC09, SUNDAY - 21.days, 1))

      assert_equal [ SUNDAY - 21.days, SUNDAY - 14.days, SUNDAY - 7.days, SUNDAY ], bars.map(&:week_start)
      assert_equal [ 1, 0, 0, 0 ], bars.map(&:error_count)
    end

    test "a tally from a week after now breaks the precondition" do
      assert_raises(ContractError) { histogram(tally(UC09, SUNDAY + 7.days, 1)) }
    end

    test "summaries have exactly one entry for every ErrorOrigin, in use-case order" do
      summaries = TallyLog.new([]).summaries

      assert_equal ErrorOrigin::VALUES, summaries.map(&:origin)
      assert summaries.all? { |s| s.error_count.zero? && s.last_occurred_at.nil? }
    end

    test "a summary counts all its origin's Errors, with the most recent time" do
      latest = SUNDAY + 2.days
      summaries = TallyLog.new([
        tally(UC13, SUNDAY - 7.days, 2, SUNDAY - 1.day),
        tally(UC13, SUNDAY, 1, latest),
        tally(UC09, SUNDAY, 5)
      ]).summaries.index_by(&:origin)

      assert_equal [ 3, latest ], [ summaries[UC13].error_count, summaries[UC13].last_occurred_at ]
      assert_equal 5, summaries[UC09].error_count
    end

    test "the result types keep their invariants" do
      assert_raises(ContractError) { tally(UC09, SUNDAY, 0) }
      assert_raises(ContractError) { tally(UC09, SUNDAY + 1.hour, 1) }
      assert_raises(ContractError) { tally(UC09, SUNDAY, 1, SUNDAY + 7.days) }
      assert_raises(ContractError) { WeeklyErrorCount.new(week_start: SUNDAY, error_count: -1) }
      assert_raises(ContractError) { UseCaseErrorSummary.new(origin: UC09, error_count: 0, last_occurred_at: SUNDAY) }
      assert_raises(ContractError) { UseCaseErrorSummary.new(origin: UC09, error_count: 1, last_occurred_at: nil) }
    end
  end
end
