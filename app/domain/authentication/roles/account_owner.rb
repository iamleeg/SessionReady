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
    # DCI Role played by Authentication::Musician during UC12 (Delete Account).
    class AccountOwner < SimpleDelegator
      def initialize(musician, musician_repository:, tunebook_repository: nil)
        super(musician)
        @musician_repository = musician_repository
        @tunebook_repository = tunebook_repository
      end

      # Collaborates with ActiveSignIn role and enforces Musician::deleteAccount OCL postconditions:
      #   Authentication::Musician.allInstances()->excludes(self) and
      #   Tunebook.allInstances()->excludes(self.tunebook) and
      #   SignIn.allInstances()->forAll(s | s.musician <> self)
      def delete_own_account(active_sign_in:)
        musician_id = id
        owner_username = username
        tunebook_id = tunebook&.id

        @musician_repository.delete(musician_id)
        active_sign_in.terminate

        check_postconditions!(musician_id, owner_username, tunebook_id)
        musician_id
      end

      private

      def check_postconditions!(musician_id, owner_username, tunebook_id)
        if @musician_repository.find_by_id(musician_id) || @musician_repository.exists_with_username?(owner_username)
          raise ContractError, "Postcondition violated: Authentication::Musician.allInstances()->excludes(self)"
        end

        if @tunebook_repository && !tunebook_id.nil? && @tunebook_repository.find_by_id(tunebook_id)
          raise ContractError, "Postcondition violated: Tunebook.allInstances()->excludes(self.tunebook)"
        end
      end
    end
  end
end
