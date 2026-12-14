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

class CachePerformancesHelperTest < ActionView::TestCase
  test "a proportion is shown as a whole percentage, rounded to the nearest" do
    assert_equal "67%", hit_percentage(Rational(2, 3))
    assert_equal "0%", hit_percentage(Rational(0, 1))
    assert_equal "100%", hit_percentage(1)
    assert_equal "1%", hit_percentage(Rational(1, 200))
  end

  test "no proportion is shown as a dash (A1, A2)" do
    assert_equal "—", hit_percentage(nil)
  end
end
