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

module Monitoring
  class UnhandledErrorRecorderTest < ActiveSupport::TestCase
    UC13 = "uc13_import_tune_from_thesession_org"
    NOW = Time.utc(2026, 12, 15, 10)

    class RecordingLog
      attr_reader :records

      def initialize = @records = []
      def record(**attributes) = @records << attributes
    end

    setup do
      @log = RecordingLog.new
      @logger = ActiveSupport::Logger.new(@log_output = StringIO.new)
      @recorder = UnhandledErrorRecorder.new(error_log: @log, clock: -> { NOW }, logger: @logger)
    end

    def raised(error)
      raise error
    rescue StandardError => e
      e
    end

    def attributed(error, use_case: "UC13", step: 3)
      ErrorAttribution.attribute_to_use_case(error, Administration::ErrorOrigin.for_use_case(use_case))
      ErrorAttribution.attribute_to_step(error, UseCaseSteps.step(use_case, step)) if step
      error
    end

    test "an Error the application handled is not recorded (R1)" do
      @recorder.report(attributed(raised(RuntimeError.new("expected"))), handled: true)

      assert_empty @log.records
    end

    test "an unhandled Error is recorded with its use case, step, time and details" do
      @recorder.report(attributed(raised(RuntimeError.new("boom\nsecond line"))), handled: false,
        source: "application.action_dispatch")

      record = @log.records.sole
      assert_equal UC13, record[:origin]
      assert_equal UseCaseSteps.step("UC13", 3), record[:step]
      assert_equal NOW, record[:occurred_at]
      assert_equal "RuntimeError: boom", record[:summary]
      assert_equal "boom\nsecond line", record[:description]
      assert_includes record[:technical_detail], "Reported by: application.action_dispatch"
      assert_match(/unhandled_error_recorder_test\.rb:\d+/, record[:technical_detail])
    end

    test "an Error outside every use-case step is Unattributed, with no step (R10)" do
      @recorder.report(raised(RuntimeError.new("boom")), handled: false)

      assert_equal [ Administration::ErrorOrigin::UNATTRIBUTED, nil ], @log.records.sole.values_at(:origin, :step)
    end

    test "an Error from a context run outside every step is Unattributed, noting the context's use case" do
      @recorder.report(attributed(raised(RuntimeError.new("boom")), step: nil), handled: false)

      record = @log.records.sole
      assert_equal [ Administration::ErrorOrigin::UNATTRIBUTED, nil ], record.values_at(:origin, :step)
      assert_includes record[:technical_detail], "Raised in UC13 outside any use-case step."
    end

    test "the causes of an Error are part of its technical detail" do
      error = begin
        begin
          raise ArgumentError, "bad tune id"
        rescue ArgumentError
          raise "could not import"
        end
      rescue RuntimeError => e
        e
      end

      @recorder.report(error, handled: false)

      assert_includes @log.records.sole[:technical_detail], "Caused by: ArgumentError: bad tune id"
    end

    test "nothing an Error says is recorded when its request included credentials, not even its causes (R7)" do
      error = begin
        begin
          raise ArgumentError, "bad input 'hunter2'"
        rescue ArgumentError
          raise "rejected 'hunter2'"
        end
      rescue RuntimeError => e
        e
      end
      ErrorAttribution.mark_carries_credentials(error)

      @recorder.report(attributed(error, use_case: "UC14"), handled: false)

      record = @log.records.sole
      text = record.values_at(:summary, :description, :technical_detail).join("\n")
      assert_no_match(/hunter2|rejected|bad input/, text)
      assert_equal "RuntimeError (message withheld: the request included credentials)", record[:summary]
      assert_includes record[:technical_detail], "Caused by: ArgumentError (message withheld: the request included credentials)"
      assert_match(/unhandled_error_recorder_test\.rb:\d+/, record[:technical_detail])
      assert_equal [ "uc14_update_credentials", UseCaseSteps.step("UC14", 3) ], record.values_at(:origin, :step)
    end

    test "a stored credential digest is never recorded, whatever the request (R7)" do
      digest = BCrypt::Password.create("secret123", cost: BCrypt::Engine::MIN_COST).to_s

      @recorder.report(raised(RuntimeError.new("unexpected row with #{digest}")), handled: false)

      text = @log.records.sole.values_at(:summary, :description, :technical_detail).join("\n")
      assert_not_includes text, digest
      assert_includes text, "unexpected row with [FILTERED]"
    end

    test "a failure to record is logged, never raised into the request or job" do
      broken_log = Object.new.tap { |log| def log.record(**) = raise(ActiveRecord::StatementInvalid, "database is locked") }
      recorder = UnhandledErrorRecorder.new(error_log: broken_log, clock: -> { NOW }, logger: @logger)

      assert_nothing_raised { recorder.report(raised(RuntimeError.new("boom")), handled: false) }
      assert_includes @log_output.string, "could not record RuntimeError: ActiveRecord::StatementInvalid"
    end

    test "is subscribed to the Rails error reporter" do
      Rails.error.report(raised(RuntimeError.new("unexpected")), handled: false)
      Rails.error.report(raised(RuntimeError.new("expected")), handled: true)

      assert_equal [ "RuntimeError: unexpected" ], Persistence::ErrorReportRecord.pluck(:summary)
    end
  end
end
