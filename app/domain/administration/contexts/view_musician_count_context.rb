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
    # DCI Context for UC17 — View Musician Count.
    # Binds the signed-in Musician Data object to the Administrator Role. Changes nothing (isQuery).
    class ViewMusicianCountContext
      # «useCaseRealization»: Errors escaping this context are counted against UC17 (UC18 R2).
      USE_CASE = "UC17"

      Result = Data.define(:musician_count)

      def initialize(sign_in_repository:, musician_repository:)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
      end

      # Enforces the OCL precondition of ViewMusicianCountContext::call:
      #   self.administrator.oclAsType(Authentication::Musician).isAdministrator and
      #   self.administrator.oclAsType(Authentication::Musician).signIns->notEmpty()
      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: administrator.signIns->notEmpty() (Administrator must be signed in)"
        end

        musician = current_sign_in.musician
        unless musician.administrator?
          raise ContractError, "Precondition violated: administrator.isAdministrator"
        end

        administrator = Roles::Administrator.new(musician, musician_repository: @musician_repository)
        Result.new(musician_count: administrator.registered_musician_count)
      end
    end
  end
end
