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

module Authentication
  module Ports
    class MusicianRepository
      def exists_with_username?(username)
        raise NotImplementedError
      end

      def find_by_username(username)
        raise NotImplementedError
      end

      def find_by_id(id)
        raise NotImplementedError
      end

      def save(musician)
        raise NotImplementedError
      end

      def update_credentials(musician_id, new_credentials)
        raise NotImplementedError
      end

      def update_dots_display_mode(musician_id, mode)
        raise NotImplementedError
      end

      def update_shortcuts_enabled(musician_id, enabled)
        raise NotImplementedError
      end

      def delete(musician_id)
        raise NotImplementedError
      end

      def count
        raise NotImplementedError
      end
    end
  end
end
