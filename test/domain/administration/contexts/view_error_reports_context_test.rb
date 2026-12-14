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
  module Contexts
    class ViewErrorReportsContextTest < ActiveSupport::TestCase
      NOW = Time.utc(2026, 12, 16, 12)

      class FakeSignIns
        def initialize(sign_in) = @sign_in = sign_in
        def current = @sign_in
      end

      class FakeLog < Ports::ErrorLog
        attr_reader :tallies

        def initialize = @tallies = []
        def recent_reports(origin:, now:) = [ [ :recent, origin, now ] ]
        def report_numbered(number) = [ :report, number ]
      end

      def context_for(administrator:, signed_in: true)
        musician = Authentication::Musician.new(id: 1, username: "admin", credentials: "digest", administrator:)
        sign_in = signed_in ? Authentication::SignIn.new(id: 7, musician:) : nil
        ViewErrorReportsContext.new(sign_in_repository: FakeSignIns.new(sign_in), error_log: FakeLog.new)
      end

      test "an Administrator sees what the ErrorLog says" do
        context = context_for(administrator: true)

        assert_equal [ NOW.utc.beginning_of_week(:sunday) ], context.overview(now: NOW).map(&:week_start)
        assert_equal ErrorOrigin::VALUES.size, context.use_case_summaries.size
        assert_equal [ [ :recent, "uc09_view_tunebook", NOW ] ], context.recent_reports(origin: "uc09_view_tunebook", now: NOW)
        assert_equal [ :report, 3 ], context.report(number: 3)
      end

      test "only a signed-in Administrator may look" do
        [ context_for(administrator: false), context_for(administrator: true, signed_in: false) ].each do |context|
          assert_raises(ContractError) { context.overview(now: NOW) }
          assert_raises(ContractError) { context.use_case_summaries }
          assert_raises(ContractError) { context.recent_reports(origin: "uc09_view_tunebook", now: NOW) }
          assert_raises(ContractError) { context.report(number: 1) }
        end
      end

      test "the chosen origin must be an ErrorOrigin" do
        assert_raises(ContractError) { context_for(administrator: true).recent_reports(origin: "uc99", now: NOW) }
      end
    end
  end
end
