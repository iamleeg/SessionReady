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
  module Contexts
    class UpdateProfilePreferencesContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @current = sign_in
        end

        def create_for(musician)
          @current = Authentication::SignIn.new(id: 1, musician: musician)
        end

        def current
          @current
        end

        def clear
          @current = nil
        end
      end

      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(musician)
          @musician = musician
        end

        def update_dots_display_mode(_musician_id, mode)
          @musician = Authentication::Musician.new(
            id: @musician.id,
            username: @musician.username,
            credentials: @musician.credentials,
            tunebook: @musician.tunebook,
            dots_display_mode: mode
          )
        end
      end

      setup do
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @musician_repo = InMemoryMusicianRepository.new(@musician)
      end

      test "updates Musician's dots_display_mode to abc and back to sheet_music" do
        context = UpdateProfilePreferencesContext.new(
          sign_in_repository: InMemorySignInRepository.new(@sign_in),
          musician_repository: @musician_repo
        )

        result = context.call(dots_display_mode: "abc")
        assert result.success?
        assert_equal "abc", result.musician.dots_display_mode

        result2 = context.call(dots_display_mode: "sheet_music")
        assert_equal "sheet_music", result2.musician.dots_display_mode
      end

      test "enforces signed-in precondition and valid DotsDisplayMode" do
        signed_out = UpdateProfilePreferencesContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          musician_repository: @musician_repo
        )
        assert_raises(Authentication::ContractError) { signed_out.call(dots_display_mode: "abc") }

        signed_in = UpdateProfilePreferencesContext.new(
          sign_in_repository: InMemorySignInRepository.new(@sign_in),
          musician_repository: @musician_repo
        )
        assert_raises(Authentication::ContractError) { signed_in.call(dots_display_mode: "midi") }
      end
    end
  end
end
