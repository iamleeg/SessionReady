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
    class ChangeShortcutPreferenceContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        attr_reader :current

        def initialize(sign_in = nil)
          @current = sign_in
        end
      end

      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        attr_reader :musician

        def initialize(musician)
          @musician = musician
        end

        def update_shortcuts_enabled(_musician_id, enabled)
          @musician = copy(shortcuts_enabled: enabled)
        end

        private

        def copy(**changes)
          Authentication::Musician.new(
            id: @musician.id,
            username: @musician.username,
            credentials: @musician.credentials,
            tunebook: @musician.tunebook,
            dots_display_mode: @musician.dots_display_mode,
            shortcuts_enabled: @musician.shortcuts_enabled?,
            **changes
          )
        end
      end

      class ForgetfulMusicianRepository < InMemoryMusicianRepository
        def update_shortcuts_enabled(_musician_id, _enabled)
          @musician
        end
      end

      class MeddlingMusicianRepository < InMemoryMusicianRepository
        def update_shortcuts_enabled(_musician_id, enabled)
          @musician = copy(shortcuts_enabled: enabled, dots_display_mode: "sheet_music")
        end
      end

      class MistakenMusicianRepository < InMemoryMusicianRepository
        def update_shortcuts_enabled(_musician_id, enabled)
          @musician = copy(id: 2, shortcuts_enabled: enabled)
        end
      end

      setup do
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash", dots_display_mode: "abc")
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @musician_repo = InMemoryMusicianRepository.new(@musician)
      end

      test "basic flow disables Shortcuts" do
        result = context.call(enabled: false)

        assert result.success?
        assert_not result.musician.shortcuts_enabled?
        assert_not @musician_repo.musician.shortcuts_enabled?
      end

      test "alternative flow A1 enables Shortcuts" do
        context.call(enabled: false)
        result = context.call(enabled: true)

        assert result.success?
        assert result.musician.shortcuts_enabled?
        assert @musician_repo.musician.shortcuts_enabled?
      end

      test "rule R5 leaves the Musician's other preferences unchanged" do
        assert_equal "abc", context.call(enabled: false).musician.dots_display_mode
      end

      test "enforces UC16 OCL precondition when no SignIn exists" do
        assert_raises(Authentication::ContractError) { context(sign_in: nil).call(enabled: false) }
      end

      test "enforces that the preference is a Boolean" do
        [ nil, "false", 0 ].each do |value|
          assert_raises(Authentication::ContractError) { context.call(enabled: value) }
        end
        assert @musician_repo.musician.shortcuts_enabled?
      end

      test "enforces OCL postcondition when the preference isn't stored" do
        assert_raises(Authentication::ContractError) do
          context(musician_repository: ForgetfulMusicianRepository.new(@musician)).call(enabled: false)
        end
      end

      test "enforces OCL postcondition when another preference changes" do
        assert_raises(Authentication::ContractError) do
          context(musician_repository: MeddlingMusicianRepository.new(@musician)).call(enabled: false)
        end
      end

      test "enforces that it's the signed-in Musician whose preference changes" do
        assert_raises(Authentication::ContractError) do
          context(musician_repository: MistakenMusicianRepository.new(@musician)).call(enabled: false)
        end
      end

      private

      def context(sign_in: @sign_in, musician_repository: @musician_repo)
        ChangeShortcutPreferenceContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          musician_repository: musician_repository
        )
      end
    end
  end
end
