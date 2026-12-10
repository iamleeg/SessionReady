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

require "delegate"

module Authentication
  module Roles
    # DCI Role played by Authentication::Musician during UC16 (Change Shortcut Preference).
    class ShortcutPreferenceHolder < SimpleDelegator
      def initialize(musician, musician_repository:)
        super(musician)
        @musician_repository = musician_repository
      end

      # Enforces Musician::changeShortcutPreference OCL postconditions:
      #   self.shortcutsEnabled = enabled
      #   self.dotsDisplayMode = self.dotsDisplayMode@pre
      def change_shortcut_preference(enabled)
        updated_musician = @musician_repository.update_shortcuts_enabled(id, enabled)

        check_postconditions!(updated_musician, enabled)
        updated_musician
      end

      private

      def check_postconditions!(updated_musician, enabled)
        unless updated_musician.is_a?(Authentication::Musician) && updated_musician.id == id
          raise ContractError, "Postcondition violated: updated Musician must be persisted"
        end

        unless updated_musician.shortcuts_enabled? == enabled
          raise ContractError, "Postcondition violated: self.shortcutsEnabled = enabled"
        end

        unless updated_musician.dots_display_mode == dots_display_mode
          raise ContractError, "Postcondition violated: self.dotsDisplayMode = self.dotsDisplayMode@pre"
        end
      end
    end
  end
end
