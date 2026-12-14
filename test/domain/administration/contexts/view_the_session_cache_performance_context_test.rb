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
    class ViewTheSessionCachePerformanceContextTest < ActiveSupport::TestCase
      NOW = Time.utc(2026, 12, 16, 12)

      class FakeSignIns
        def initialize(sign_in) = @sign_in = sign_in
        def current = @sign_in
      end

      class FakeLog < Ports::CacheLookupLog
        def tallies = [ CacheLookupTally.new(week_start: Time.utc(2026, 12, 13), hits: 2, misses: 1) ]
        def record_lookup(**) = flunk("UC19 R7: looking must not count a lookup")
      end

      def context_for(administrator:, signed_in: true)
        musician = Authentication::Musician.new(id: 1, username: "admin", credentials: "digest", administrator:)
        sign_in = signed_in ? Authentication::SignIn.new(id: 7, musician:) : nil
        ViewTheSessionCachePerformanceContext.new(sign_in_repository: FakeSignIns.new(sign_in), cache_lookup_log: FakeLog.new)
      end

      test "an Administrator sees what the CacheLookupLog says" do
        context = context_for(administrator: true)

        assert_equal [ [ Time.utc(2026, 12, 13), 2, 1 ] ], context.overview(now: NOW).map { |w| [ w.week_start, w.hits, w.misses ] }
        assert_equal LookupTotals.new(hits: 2, misses: 1), context.totals
      end

      test "only a signed-in Administrator may look" do
        [ context_for(administrator: false), context_for(administrator: true, signed_in: false) ].each do |context|
          assert_raises(ContractError) { context.overview(now: NOW) }
          assert_raises(ContractError) { context.totals }
        end
      end

      test "it realizes UC19" do
        assert_equal "UC19", ViewTheSessionCachePerformanceContext::USE_CASE
      end
    end
  end
end
