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
    # Makes a group of changes all-or-nothing. Every Musician owns exactly one Tunebook from registering
    # until deleting their account; creating (UC01) or deleting (UC12) the Musician and their holdings
    # happens inside one unit of work, so a failure part-way never leaves one without the other.
    class UnitOfWork
      # Runs the block; if it raises, none of its changes persist and the exception propagates.
      def within
        raise NotImplementedError
      end
    end
  end
end
