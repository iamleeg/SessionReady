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
    # DCI Context for UC01 — Register.
    # Binds a new Musician Data object to the Registrant Role and enacts registration.
    class RegisterMusicianContext
      # «useCaseRealization»: Errors escaping this context are counted against UC01 (UC18 R2).
      USE_CASE = "UC01"

      Result = Data.define(:success, :sign_in, :error_code, :error_message) do
        def success?
          success
        end

        def musician
          sign_in&.musician
        end

        def self.success(sign_in:)
          new(success: true, sign_in: sign_in, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, sign_in: nil, error_code: error_code, error_message: error_message)
        end
      end

      def initialize(musician_repository:, sign_in_repository:, credential_manager:, account_holdings:, unit_of_work:)
        @musician_repository = musician_repository
        @sign_in_repository = sign_in_repository
        @credential_manager = credential_manager
        @account_holdings = account_holdings
        @unit_of_work = unit_of_work
      end

      def call(username:, credentials:, credentials_confirmation:)
        normalized_username = username.to_s.strip
        raw_credentials = credentials.to_s
        raw_confirmation = credentials_confirmation.to_s

        if normalized_username.empty? || raw_credentials.empty?
          return Result.failure(
            error_code: :missing_input,
            error_message: "Username and password are required."
          )
        end

        if raw_credentials != raw_confirmation
          return Result.failure(
            error_code: :credentials_mismatch,
            error_message: "Password and confirmation do not match."
          )
        end

        if @musician_repository.exists_with_username?(normalized_username)
          return Result.failure(
            error_code: :username_taken,
            error_message: "Username is already taken. Please choose a different username."
          )
        end

        credential_digest = @credential_manager.hash_credentials(raw_credentials)
        musician = Authentication::Musician.new(
          username: normalized_username,
          credentials: credential_digest
        )

        registrant = Authentication::Roles::Registrant.new(
          musician,
          musician_repository: @musician_repository,
          sign_in_repository: @sign_in_repository,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )

        saved_sign_in = registrant.register
        Result.success(sign_in: saved_sign_in)
      end
    end
  end
end
