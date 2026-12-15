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

module Music
  # Music's side of a Musician's account: every Musician owns exactly one Tunebook, from registering (UC01)
  # until deleting their account (UC12). Implements Authentication's AccountHoldings port.
  class TunebookHoldings < Authentication::Ports::AccountHoldings
    def initialize(tunebook_repository:)
      @tunebook_repository = tunebook_repository
    end

    #   pre:  musician.tunebook.oclIsUndefined()
    #   post: not musician.tunebook.oclIsUndefined() and musician.tunebook.tunes->isEmpty()
    def provision_for(musician)
      if @tunebook_repository.find_for_owner(musician.id)
        raise ContractError, "Precondition violated: musician.tunebook.oclIsUndefined()"
      end

      tunebook = @tunebook_repository.create_for_owner(musician.id)
      unless tunebook.is_a?(Tunebook) && tunebook.owner_id == musician.id && tunebook.empty?
        raise ContractError, "Postcondition violated: the newly registered Musician owns an empty Tunebook"
      end

      tunebook
    end

    #   post: musician.tunebook.oclIsUndefined()
    def release_for(musician)
      @tunebook_repository.delete_for_owner(musician.id)
      return unless @tunebook_repository.find_for_owner(musician.id)

      raise ContractError, "Postcondition violated: musician.tunebook.oclIsUndefined()"
    end
  end
end
