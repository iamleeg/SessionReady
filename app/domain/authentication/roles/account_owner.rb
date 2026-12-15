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
      def initialize(musician, musician_repository:, account_holdings:, unit_of_work:)
        super(musician)
        @musician_repository = musician_repository
        @account_holdings = account_holdings
        @unit_of_work = unit_of_work
      end

      # Collaborates with ActiveSignIn role and enforces Musician::deleteAccount OCL postconditions:
      #   Authentication::Musician.allInstances()->excludes(self) and
      #   SignIn.allInstances()->forAll(s | s.musician <> self)
      # That includes their SignIns on other devices. The current one ends last, once the account has gone,
      # so that a failure part-way leaves the Musician signed in.
      # Discarding the Musician's Tunebook is the AccountHoldings' postcondition (UC12).
      def delete_own_account(active_sign_in:)
        musician_id = id
        owner_username = username

        # The Musician, their other SignIns and their Tunebook go together or not at all.
        @unit_of_work.within do
          active_sign_in.terminate_others
          @account_holdings.release_for(__getobj__)
          @musician_repository.delete(musician_id)
        end
        active_sign_in.terminate

        check_postconditions!(musician_id, owner_username)
        musician_id
      end

      private

      def check_postconditions!(musician_id, owner_username)
        if @musician_repository.find_by_id(musician_id) || @musician_repository.exists_with_username?(owner_username)
          raise ContractError, "Postcondition violated: Authentication::Musician.allInstances()->excludes(self)"
        end
      end
    end
  end
end
