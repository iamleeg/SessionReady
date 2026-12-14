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
  module Contexts
    # DCI Context for UC12 — Delete Account.
    # Binds the Musician to AccountOwner and their SignIn to ActiveSignIn, then enacts their collaboration.
    class DeleteAccountContext
      # «useCaseRealization»: Errors escaping this context are counted against UC12 (UC18 R2).
      USE_CASE = "UC12"

      Result = Data.define(:success, :deleted_musician_id) do
        def success?
          success
        end

        def self.success(deleted_musician_id:)
          new(success: true, deleted_musician_id: deleted_musician_id)
        end
      end

      def initialize(sign_in_repository:, musician_repository:, account_holdings:, unit_of_work:)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
        @account_holdings = account_holdings
        @unit_of_work = unit_of_work
      end

      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        account_owner = Authentication::Roles::AccountOwner.new(
          current_sign_in.musician,
          musician_repository: @musician_repository,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )
        active_sign_in = Authentication::Roles::ActiveSignIn.new(
          current_sign_in,
          sign_in_repository: @sign_in_repository
        )

        deleted_id = account_owner.delete_own_account(active_sign_in: active_sign_in)
        Result.success(deleted_musician_id: deleted_id)
      end
    end
  end
end
