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

module Administration
  module Roles
    # DCI Role played by Authentication::Musician during UC17 (View Musician Count), when that Musician
    # is an Administrator.
    class Administrator < SimpleDelegator
      def initialize(musician, musician_repository:)
        super(musician)
        @musician_repository = musician_repository
      end

      # Every Musician who has an account, Administrators included (UC17 R1), counted now (UC17 R2):
      #   post: result = Authentication::Musician.allInstances()->size()
      def registered_musician_count
        @musician_repository.count
      end
    end
  end
end
