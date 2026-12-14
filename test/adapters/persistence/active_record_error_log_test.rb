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
  class ActiveRecordErrorLogTest < ActiveSupport::TestCase
    UC13 = "uc13_import_tune_from_thesession_org"
    STEP = Administration::UseCaseStep.new(use_case: UC13, number: 3)

    setup do
      @log = ActiveRecordErrorLog.new
    end

    def record(origin: UC13, step: STEP, at: Time.utc(2026, 12, 15, 10), summary: "RuntimeError: boom")
      @log.record(origin:, step:, occurred_at: at, summary:, description: "boom", technical_detail: "app/x.rb:1")
    end

    def tally(origin, week_start)
      ErrorTallyRecord.find_by(origin:, week_start:)
    end

    test "keeps an Error Report with its origin, step and a number" do
      report = record

      assert_kind_of Integer, report.number
      stored = ErrorReportRecord.find(report.number)
      assert_equal [ UC13, UC13, 3, "RuntimeError: boom" ],
        [ stored.origin, stored.step_use_case, stored.step_number, stored.summary ]
    end

    test "counts each Error against its origin in its UTC Sunday week, and no other tally changes" do
      sunday = Time.utc(2026, 12, 13)
      record(at: sunday + 1.day)
      record(at: sunday + 6.days + 23.hours)
      record(at: sunday + 7.days)
      record(origin: Administration::ErrorOrigin::UNATTRIBUTED, step: nil, at: sunday + 2.days)

      assert_equal 2, tally(UC13, sunday).count
      assert_equal sunday + 6.days + 23.hours, tally(UC13, sunday).last_occurred_at
      assert_equal 1, tally(UC13, sunday + 7.days).count
      assert_equal 1, tally(Administration::ErrorOrigin::UNATTRIBUTED, sunday).count
    end

    test "the most recent occurrence is kept even when Errors are recorded out of order" do
      sunday = Time.utc(2026, 12, 13)
      record(at: sunday + 3.days)
      record(at: sunday + 1.day)

      assert_equal sunday + 3.days, tally(UC13, sunday).last_occurred_at
    end

    test "refuses a report that breaks the ErrorReport invariants, and counts nothing" do
      assert_raises(Administration::ContractError) { record(step: nil) }
      assert_raises(Administration::ContractError) { record(summary: "") }

      assert_equal 0, ErrorTallyRecord.count
      assert_equal 0, ErrorReportRecord.count
    end

    test "the recent reports of an origin are those of the current and previous weeks, newest first" do
      sunday = Time.utc(2026, 12, 13)
      record(at: sunday - 7.days - 1.second)
      older = record(at: sunday - 7.days)
      newer = record(at: sunday + 1.day)
      record(origin: Administration::ErrorOrigin::UNATTRIBUTED, step: nil, at: sunday + 1.day)

      assert_equal [ newer, older ], @log.recent_reports(origin: UC13, now: sunday + 2.days)
    end

    test "finds a report by its number, or nothing" do
      report = record

      assert_equal report, @log.report_numbered(report.number)
      assert_nil @log.report_numbered(report.number + 1)
    end

    test "supplies its tallies" do
      sunday = Time.utc(2026, 12, 13)
      record(at: sunday + 1.day)
      record(at: sunday + 2.days)

      assert_equal [ Administration::ErrorTally.new(origin: UC13, week_start: sunday, count: 2, last_occurred_at: sunday + 2.days) ],
        @log.tallies
    end

    test "pruning keeps the reports of the current and previous weeks, and every count (R6)" do
      sunday = Time.utc(2026, 12, 13)
      old = record(at: sunday - 7.days - 1.second)
      previous_week = record(at: sunday - 7.days)
      this_week = record(at: sunday + 1.hour)

      @log.prune_reports(now: sunday + 2.days)

      assert_equal [ previous_week.number, this_week.number ], ErrorReportRecord.order(:id).pluck(:id)
      assert_not ErrorReportRecord.exists?(old.number)
      assert_equal 1, tally(UC13, sunday - 14.days).count
    end
  end
end
