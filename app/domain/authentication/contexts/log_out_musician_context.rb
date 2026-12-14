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
    # DCI Context for UC15 — Log Out.
    # Binds the current SignIn Data object to the ActiveSignIn Role and terminates it.
    class LogOutMusicianContext
      # «useCaseRealization»: Errors escaping this context are counted against UC15 (UC18 R2).
      USE_CASE = "UC15"

      Result = Data.define(:success, :ended_sign_in_id) do
        def success?
          success
        end

        def self.success(ended_sign_in_id:)
          new(success: true, ended_sign_in_id: ended_sign_in_id)
        end
      end

      def initialize(sign_in_repository:)
        @sign_in_repository = sign_in_repository
      end

      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        active_sign_in = Authentication::Roles::ActiveSignIn.new(
          current_sign_in,
          sign_in_repository: @sign_in_repository
        )

        ended_id = active_sign_in.terminate
        Result.success(ended_sign_in_id: ended_id)
      end
    end
  end
end
