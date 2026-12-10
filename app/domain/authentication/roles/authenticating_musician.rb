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
    # DCI Role played by Authentication::Musician during UC02 (Log In).
    class AuthenticatingMusician < SimpleDelegator
      def initialize(musician, sign_in_repository:, credential_manager:)
        super(musician)
        @sign_in_repository = sign_in_repository
        @credential_manager = credential_manager
      end

      def valid_credentials?(raw_credentials)
        @credential_manager.verify_credentials(raw_credentials, credentials)
      end

      # Enforces UC02 OCL postcondition:
      #   SignIn.allInstances()->exists(s |
      #     s.oclIsNew() and not s.musician.oclIsUndefined() and not s.musician.tunebook.oclIsUndefined())
      def establish_sign_in
        sign_in = Authentication::SignIn.new(musician: __getobj__)
        saved_sign_in = @sign_in_repository.save(sign_in)

        check_postconditions!(saved_sign_in)
        saved_sign_in
      end

      private

      def check_postconditions!(sign_in)
        unless sign_in.is_a?(Authentication::SignIn) && !sign_in.id.nil?
          raise ContractError, "Postcondition violated: a new persisted SignIn must exist"
        end

        unless sign_in.musician.is_a?(Authentication::Musician) && sign_in.musician.id == id
          raise ContractError, "Postcondition violated: SignIn must identify the authenticated Musician"
        end

        unless sign_in.musician.tunebook.is_a?(Music::Tunebook)
          raise ContractError, "Postcondition violated: authenticated Musician's Tunebook must be available"
        end
      end
    end
  end
end
