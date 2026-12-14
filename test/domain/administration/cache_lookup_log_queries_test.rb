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
  # The UC19 value types, and the queries the model defines on CacheLookupLog from its tallies
  # (weeklyHistogram, totals).
  class CacheLookupLogQueriesTest < ActiveSupport::TestCase
    SUNDAY = Time.utc(2026, 12, 13)
    NOW = SUNDAY + 3.days + 12.hours

    class TallyLog < Ports::CacheLookupLog
      def initialize(tallies) = @tallies = tallies
      attr_reader :tallies
    end

    def tally(week_start, hits, misses) = CacheLookupTally.new(week_start:, hits:, misses:)
    def histogram(*tallies) = TallyLog.new(tallies).weekly_histogram(now: NOW)

    test "with no lookups the histogram has a single empty bar for the current week, with no proportion (A1)" do
      assert_equal [ WeeklyLookupCount.new(week_start: SUNDAY, hits: 0, misses: 0) ], histogram
      assert_nil histogram.first.hit_proportion
    end

    test "each bar has its week's Cache Hits and Cache Misses, oldest first, ending with the current week" do
      bars = histogram(tally(SUNDAY - 7.days, 1, 1), tally(SUNDAY, 3, 0))

      assert_equal [ [ SUNDAY - 7.days, 1, 1 ], [ SUNDAY, 3, 0 ] ], bars.map { |w| [ w.week_start, w.hits, w.misses ] }
      assert_equal [ Rational(1, 2), 1 ], bars.map(&:hit_proportion)
    end

    test "every week from the first lookup has a bar; a week with none has no proportion (A2, R6)" do
      bars = histogram(tally(SUNDAY - 21.days, 1, 0))

      assert_equal [ SUNDAY - 21.days, SUNDAY - 14.days, SUNDAY - 7.days, SUNDAY ], bars.map(&:week_start)
      assert_equal [ 1, nil, nil, nil ], bars.map(&:hit_proportion)
    end

    test "a tally from a week after now breaks the precondition" do
      assert_raises(ContractError) { histogram(tally(SUNDAY + 7.days, 1, 0)) }
    end

    test "totals add up every week, and the proportion is exact" do
      totals = TallyLog.new([ tally(SUNDAY - 7.days, 1, 1), tally(SUNDAY, 1, 0) ]).totals

      assert_equal [ 2, 1, Rational(2, 3) ], [ totals.hits, totals.misses, totals.hit_proportion ]
    end

    test "with no lookups the totals are zero, with no proportion" do
      totals = TallyLog.new([]).totals

      assert_equal [ 0, 0, nil ], [ totals.hits, totals.misses, totals.hit_proportion ]
    end

    test "a tally counts at least one lookup, in a week that starts on Sunday" do
      assert_raises(ContractError) { tally(SUNDAY, 0, 0) }
      assert_raises(ContractError) { tally(SUNDAY + 1.day, 1, 0) }
      assert_raises(ContractError) { tally(SUNDAY, -1, 2) }
    end

    test "counts are never negative" do
      assert_raises(ContractError) { WeeklyLookupCount.new(week_start: SUNDAY, hits: -1, misses: 0) }
      assert_raises(ContractError) { LookupTotals.new(hits: 0, misses: -1) }
    end

    test "Week.through runs from the earliest week to the current one" do
      assert_equal [ SUNDAY ], Week.through(NOW, [])
      assert_equal [ SUNDAY - 7.days, SUNDAY ], Week.through(NOW, [ SUNDAY, SUNDAY - 7.days ])
      assert_raises(ContractError) { Week.through(NOW, [ SUNDAY + 7.days ]) }
    end
  end
end
