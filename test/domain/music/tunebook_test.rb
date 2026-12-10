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

module Music
  class TunebookTest < ActiveSupport::TestCase
    test "constructs a Tunebook with unique Tune titles" do
      t1 = Music::Tune.new(title: "The Kesh Jig")
      t2 = Music::Tune.new(title: "The Banshee")
      tunebook = Music::Tunebook.new(id: 1, tunes: [ t1, t2 ])

      assert_not tunebook.empty?
      assert tunebook.includes_title?("The Kesh Jig")
      assert_not tunebook.includes_title?("Cooley's")
    end

    test "enforces OCL invariant tunes->isUnique(t | t.title)" do
      t1 = Music::Tune.new(title: "The Kesh Jig")
      t2 = Music::Tune.new(title: "The Kesh Jig")

      assert_raises(Music::ContractError) do
        Music::Tunebook.new(id: 1, tunes: [ t1, t2 ])
      end
    end
  end
end
