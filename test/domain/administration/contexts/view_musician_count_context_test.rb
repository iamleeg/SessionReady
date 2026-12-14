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
    class ViewMusicianCountContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in)
          @current = sign_in
        end

        def current
          @current
        end
      end

      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(count)
          @count = count
        end

        def count
          @count
        end
      end

      def context_for(musician, musician_count: 3)
        sign_in = musician && Authentication::SignIn.new(id: 10, musician: musician)
        ViewMusicianCountContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          musician_repository: InMemoryMusicianRepository.new(musician_count)
        )
      end

      def administrator
        Authentication::Musician.new(id: 1, username: "admin", credentials: "digest", administrator: true)
      end

      test "gives a signed-in Administrator the number of registered Musicians" do
        result = context_for(administrator, musician_count: 3).call

        assert_equal 3, result.musician_count
      end

      test "refuses a signed-in Musician who is not an Administrator" do
        musician = Authentication::Musician.new(id: 2, username: "fiddler", credentials: "digest")

        error = assert_raises(Administration::ContractError) { context_for(musician).call }
        assert_match(/isAdministrator/, error.message)
      end

      test "refuses when nobody is signed in" do
        error = assert_raises(Administration::ContractError) { context_for(nil).call }
        assert_match(/signIns->notEmpty\(\)/, error.message)
      end
    end
  end
end
