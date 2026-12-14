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
  class ErrorReportTest < ActiveSupport::TestCase
    STEP = UseCaseStep.new(use_case: "uc13_import_tune_from_thesession_org", number: 3)

    def report(**overrides)
      ErrorReport.new(**{
        number: nil, origin: "uc13_import_tune_from_thesession_org", step: STEP, occurred_at: Time.current,
        summary: "RuntimeError: boom", description: "boom", technical_detail: "app/x.rb:1"
      }.merge(overrides))
    end

    test "an attributed Error Report has a step" do
      assert_equal STEP, report.step
      assert_raises(ContractError) { report(step: nil) }
    end

    test "an Unattributed Error Report has no step" do
      assert_nil report(origin: ErrorOrigin::UNATTRIBUTED, step: nil).step
      assert_raises(ContractError) { report(origin: ErrorOrigin::UNATTRIBUTED, step: STEP) }
    end

    test "an Error Report has a summary" do
      assert_raises(ContractError) { report(summary: "") }
      assert_raises(ContractError) { report(summary: nil) }
    end

    test "an Error Report's origin is an ErrorOrigin" do
      assert_raises(ContractError) { report(origin: "uc99_nothing") }
    end

    test "a use-case step is a positive step of a use case" do
      assert_equal "UC13 step 3", STEP.to_s
      assert_raises(ContractError) { UseCaseStep.new(use_case: "uc13_import_tune_from_thesession_org", number: 0) }
      assert_raises(ContractError) { UseCaseStep.new(use_case: ErrorOrigin::UNATTRIBUTED, number: 1) }
    end

    test "ErrorOrigin finds the origin of a use case by its number, and back" do
      assert_equal "uc04_import_tunebook_from_thesession_org", ErrorOrigin.for_use_case("UC04")
      assert_equal "UC04", ErrorOrigin.use_case("uc04_import_tunebook_from_thesession_org")
      assert_nil ErrorOrigin.use_case(ErrorOrigin::UNATTRIBUTED)
      assert_raises(ContractError) { ErrorOrigin.for_use_case("UC99") }
    end

    test "a week starts at 00:00 UTC on Sunday (R4)" do
      sunday = Time.utc(2026, 12, 13)
      assert_equal sunday, Week.start_of(Time.utc(2026, 12, 13, 0, 0, 0))
      assert_equal sunday, Week.start_of(Time.utc(2026, 12, 19, 23, 59, 59))
      assert_equal sunday + 7.days, Week.start_of(Time.utc(2026, 12, 20, 0, 0, 0))
      # 23:30 on Saturday in New York is already Sunday in UTC.
      assert_equal sunday + 7.days, Week.start_of(Time.utc(2026, 12, 20, 4, 30).in_time_zone("America/New_York"))
    end

    test "the week start agrees with the model's weekStartOf (t - (t - 259200).mod(604800))" do
      [ Time.utc(1970, 1, 4), Time.utc(2026, 12, 14, 9, 30), Time.utc(2027, 3, 6, 23, 59, 59) ].each do |time|
        t = time.to_i
        assert_equal t - (t - 259_200) % 604_800, Week.start_of(time).to_i
      end
    end
  end
end
