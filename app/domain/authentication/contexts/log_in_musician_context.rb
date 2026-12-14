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
    # DCI Context for UC02 — Log In.
    # Binds an existing Musician Data object to the AuthenticatingMusician Role.
    class LogInMusicianContext
      # «useCaseRealization»: Errors escaping this context are counted against UC02 (UC18 R2).
      USE_CASE = "UC02"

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

      def initialize(musician_repository:, sign_in_repository:, credential_manager:)
        @musician_repository = musician_repository
        @sign_in_repository = sign_in_repository
        @credential_manager = credential_manager
      end

      def call(username:, credentials:)
        normalized_username = username.to_s.strip
        raw_credentials = credentials.to_s

        musician = normalized_username.empty? ? nil : @musician_repository.find_by_username(normalized_username)
        unless musician
          return Result.failure(
            error_code: :invalid_credentials,
            error_message: "Sign-in failed: invalid username or password."
          )
        end

        authenticating_musician = Authentication::Roles::AuthenticatingMusician.new(
          musician,
          sign_in_repository: @sign_in_repository,
          credential_manager: @credential_manager
        )

        unless authenticating_musician.valid_credentials?(raw_credentials)
          return Result.failure(
            error_code: :invalid_credentials,
            error_message: "Sign-in failed: invalid username or password."
          )
        end

        saved_sign_in = authenticating_musician.establish_sign_in
        # Where the Musician goes next (their Tunebook or a Suggested Tune) depends on their Tunebook, which
        # Authentication cannot see: the web layer decides (ApplicationController#landing_path).
        Result.success(sign_in: saved_sign_in)
      end
    end
  end
end
