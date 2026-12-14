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

module Persistence
  class ActiveRecordCacheLookupLogTest < ActiveSupport::TestCase
    SUNDAY = Time.utc(2026, 12, 13)
    HIT = Administration::LookupOutcome::HIT
    MISS = Administration::LookupOutcome::MISS

    setup { @log = ActiveRecordCacheLookupLog.new }

    def counts = @log.tallies.map { |t| [ t.week_start, t.hits, t.misses ] }

    test "each lookup adds one to its week's hits or misses, and to no other week" do
      @log.record_lookup(outcome: HIT, occurred_at: SUNDAY + 1.hour)
      @log.record_lookup(outcome: MISS, occurred_at: SUNDAY + 2.days)
      @log.record_lookup(outcome: HIT, occurred_at: SUNDAY + 6.days + 23.hours)
      @log.record_lookup(outcome: MISS, occurred_at: SUNDAY - 1.second)

      assert_equal [ [ SUNDAY - 7.days, 0, 1 ], [ SUNDAY, 2, 1 ] ], counts
    end

    test "a week has one tally however many lookups it has" do
      5.times { @log.record_lookup(outcome: HIT, occurred_at: SUNDAY + 1.day) }

      assert_equal [ [ SUNDAY, 5, 0 ] ], counts
      assert_equal 1, CacheLookupTallyRecord.count
    end

    test "an outcome must be a LookupOutcome" do
      assert_raises(Administration::ContractError) { @log.record_lookup(outcome: "maybe", occurred_at: SUNDAY) }
      assert_empty @log.tallies
    end
  end
end
