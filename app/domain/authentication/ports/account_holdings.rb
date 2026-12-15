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
    # What a Musician's account holds beyond Authentication: provisioned when they register (UC01) and
    # released when they delete their account (UC12).
    #
    # Dependency inversion: Authentication declares this port and Music implements it
    # (Music::TunebookHoldings), so Authentication does not depend on Music.
    class AccountHoldings
      # Gives a newly registered Musician what every Musician owns, and nothing in it.
      #   pre:  musician.tunebook.oclIsUndefined()
      #   post: not musician.tunebook.oclIsUndefined() and musician.tunebook.tunes->isEmpty()
      def provision_for(musician)
        raise NotImplementedError
      end

      # Discards everything the Musician owns, before their account is deleted.
      #   post: musician.tunebook.oclIsUndefined()
      def release_for(musician)
        raise NotImplementedError
      end
    end
  end
end
