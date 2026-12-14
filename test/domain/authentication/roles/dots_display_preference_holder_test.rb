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

module Authentication
  module Roles
    class DotsDisplayPreferenceHolderTest < ActiveSupport::TestCase
      test "exposes engraved Dots as the default display preference" do
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hashed:pw")
        holder = DotsDisplayPreferenceHolder.new(musician)

        assert_equal "sheet_music", holder.dots_display_mode
        assert holder.engraved_dots?
        assert_not holder.raw_abc?
      end

      test "exposes raw ABC Notation when Musician prefers abc" do
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:pw",
          dots_display_mode: "abc"
        )
        holder = DotsDisplayPreferenceHolder.new(musician)

        assert_equal "abc", holder.dots_display_mode
        assert holder.raw_abc?
        assert_not holder.engraved_dots?
      end

      test "enforces precondition that role is played by a Musician" do
        assert_raises(Authentication::ContractError) do
          DotsDisplayPreferenceHolder.new(nil)
        end

        assert_raises(Authentication::ContractError) do
          DotsDisplayPreferenceHolder.new("not a musician")
        end
      end
    end
  end
end
