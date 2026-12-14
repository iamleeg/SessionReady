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
    # DCI Role played by Authentication::Musician when the system needs to
    # respect the Musician's preference between engraved Dots and raw ABC Notation.
    class DotsDisplayPreferenceHolder < SimpleDelegator
      def initialize(musician)
        unless musician.is_a?(Authentication::Musician)
          raise ContractError, "Precondition violated: DotsDisplayPreferenceHolder must be played by a Musician"
        end

        super(musician)
      end

      def dots_display_mode
        mode = __getobj__.dots_display_mode
        unless DotsDisplayMode.valid?(mode)
          raise ContractError, "Invariant violated: Musician.dotsDisplayMode must be a valid DotsDisplayMode"
        end

        mode
      end

      def engraved_dots?
        dots_display_mode == DotsDisplayMode::DEFAULT
      end

      def raw_abc?
        dots_display_mode == "abc"
      end
    end
  end
end
