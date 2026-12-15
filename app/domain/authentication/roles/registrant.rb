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
    # DCI Role played by Authentication::Musician during UC01 (Register).
    class Registrant < SimpleDelegator
      def initialize(musician, musician_repository:, sign_in_repository:, account_holdings:, unit_of_work:)
        super(musician)
        @musician_repository = musician_repository
        @sign_in_repository = sign_in_repository
        @account_holdings = account_holdings
        @unit_of_work = unit_of_work
      end

      # Enforces UC01 OCL postcondition:
      #   SignIn.allInstances()->exists(s |
      #     s.oclIsNew() and s.musician.oclIsNew() and
      #     not s.musician.tunebook.oclIsUndefined() and s.musician.tunebook.tunes->isEmpty())
      # The empty Tunebook is the AccountHoldings' postcondition: Authentication cannot see Tunebooks.
      #   Authentication::Musician.allInstances()->forAll(m | m.oclIsNew() implies m.shortcutsEnabled)
      #   Authentication::Musician.allInstances()->forAll(m | m.oclIsNew() implies not m.isAdministrator)
      def register
        # The new Musician and their Tunebook exist together or not at all.
        saved_musician = @unit_of_work.within do
          @musician_repository.save(__getobj__).tap { |musician| @account_holdings.provision_for(musician) }
        end
        sign_in = Authentication::SignIn.new(musician: saved_musician)
        saved_sign_in = @sign_in_repository.save(sign_in)

        check_postconditions!(saved_sign_in, username)
        saved_sign_in
      end

      private

      def check_postconditions!(sign_in, expected_username)
        unless sign_in.is_a?(Authentication::SignIn) && !sign_in.id.nil?
          raise ContractError, "Postcondition violated: a new persisted SignIn must exist"
        end

        musician = sign_in.musician
        unless musician.is_a?(Authentication::Musician) && !musician.id.nil? && musician.username == expected_username
          raise ContractError, "Postcondition violated: SignIn must reference the newly created Musician"
        end

        unless musician.shortcuts_enabled?
          raise ContractError, "Postcondition violated: newly created Musician must have Shortcuts enabled"
        end

        if musician.administrator?
          raise ContractError, "Postcondition violated: newly created Musician must not be an Administrator"
        end
      end
    end
  end
end
