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

module Administration
  module Contexts
    # The precondition every Administration use case shares (UC17, UC18, UC19): the Musician playing the
    # Administrator role is signed in, and is an Administrator.
    #   pre: self.administrator.isSignedInAdministrator, where the Administrator role defines
    #     isSignedInAdministrator : Boolean = self.oclAsType(Authentication::Musician).isAdministrator and
    #                                         self.oclAsType(Authentication::Musician).signIns->notEmpty()
    # A context that includes this module has a @sign_in_repository.
    module SignedInAdministrator
      private

      # The signed-in Musician who is an Administrator; raises ContractError otherwise.
      def signed_in_administrator
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: administrator.signIns->notEmpty() (Administrator must be signed in)"
        end

        musician = current_sign_in.musician
        raise ContractError, "Precondition violated: administrator.isAdministrator" unless musician.administrator?

        musician
      end
    end
  end
end
