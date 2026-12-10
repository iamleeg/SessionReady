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
  class SignInTest < ActiveSupport::TestCase
    test "constructs a valid SignIn associated with a Musician" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret")
      sign_in = Authentication::SignIn.new(musician: musician, id: 1)

      assert_equal 1, sign_in.id
      assert_equal musician, sign_in.musician
    end

    test "enforces OCL invariant not self.musician.oclIsUndefined()" do
      assert_raises(Authentication::ContractError) do
        Authentication::SignIn.new(musician: nil)
      end

      assert_raises(Authentication::ContractError) do
        Authentication::SignIn.new(musician: "not-a-musician")
      end
    end
  end
end
