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
    # DCI Context for UC14 — Update Credentials.
    # Binds the signed-in Musician Data object to the CredentialHolder Role and their SignIn to ActiveSignIn.
    class UpdateCredentialsContext
      # «useCaseRealization»: Errors escaping this context are counted against UC14 (UC18 R2).
      USE_CASE = "UC14"

      Result = Data.define(:success, :musician, :error_code, :error_message) do
        def success?
          success
        end

        def self.success(musician:)
          new(success: true, musician: musician, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, musician: nil, error_code: error_code, error_message: error_message)
        end
      end

      def initialize(sign_in_repository:, musician_repository:, credential_manager:)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
        @credential_manager = credential_manager
      end

      def call(current_credentials:, new_credentials:, new_credentials_confirmation:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        raw_current = current_credentials.to_s
        raw_new = new_credentials.to_s
        raw_confirmation = new_credentials_confirmation.to_s

        credential_holder = Authentication::Roles::CredentialHolder.new(
          current_sign_in.musician,
          musician_repository: @musician_repository,
          credential_manager: @credential_manager
        )

        unless credential_holder.valid_current_credentials?(raw_current)
          return Result.failure(
            error_code: :invalid_current_credentials,
            error_message: "Current password is invalid."
          )
        end

        if raw_new.empty?
          return Result.failure(
            error_code: :missing_input,
            error_message: "New password is required."
          )
        end

        if raw_new != raw_confirmation
          return Result.failure(
            error_code: :credentials_mismatch,
            error_message: "New password and confirmation do not match."
          )
        end

        updated_musician = credential_holder.replace_credentials(
          raw_current: raw_current,
          raw_new: raw_new
        )

        Authentication::Roles::ActiveSignIn.new(
          current_sign_in,
          sign_in_repository: @sign_in_repository
        ).terminate_others

        Result.success(musician: updated_musician)
      end
    end
  end
end
