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
      def initialize(musician, musician_repository:, sign_in_repository:)
        super(musician)
        @musician_repository = musician_repository
        @sign_in_repository = sign_in_repository
      end

      # Enforces UC01 OCL postcondition:
      #   SignIn.allInstances()->exists(s |
      #     s.oclIsNew() and s.musician.oclIsNew() and s.musician.tunebook.tunes->isEmpty())
      #   Authentication::Musician.allInstances()->forAll(m | m.oclIsNew() implies m.shortcutsEnabled)
      def register
        saved_musician = @musician_repository.save(__getobj__)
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

        unless musician.tunebook.is_a?(Music::Tunebook) && musician.tunebook.empty?
          raise ContractError, "Postcondition violated: newly created Musician must have an empty Tunebook"
        end

        unless musician.shortcuts_enabled?
          raise ContractError, "Postcondition violated: newly created Musician must have Shortcuts enabled"
        end
      end
    end
  end
end
