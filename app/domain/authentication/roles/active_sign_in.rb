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
    # DCI Role played by Authentication::SignIn during UC15 (Log Out), UC12 (Delete Account),
    # and UC14 (Update Credentials).
    class ActiveSignIn < SimpleDelegator
      def initialize(sign_in, sign_in_repository:)
        super(sign_in)
        @sign_in_repository = sign_in_repository
      end

      # Enforces SignIn::end OCL postcondition:
      #   SignIn.allInstances()->excludes(self)
      def terminate
        ended_id = id
        @sign_in_repository.delete(ended_id)

        unless @sign_in_repository.find_by_id(ended_id).nil? && @sign_in_repository.current.nil?
          raise ContractError, "Postcondition violated: SignIn.allInstances()->excludes(self)"
        end

        ended_id
      end

      # Ends the Musician's SignIns everywhere else, leaving this one active.
      def terminate_others
        @sign_in_repository.delete_others(__getobj__)

        if @sign_in_repository.current&.id != id
          raise ContractError, "Postcondition violated: the Musician's current SignIn must remain active"
        end
      end
    end
  end
end
