module Authentication
  module Contexts
    # DCI Context for UC02 — Log In.
    # Binds an existing Musician Data object to the AuthenticatingMusician Role.
    class LogInMusicianContext
      Result = Data.define(:success, :sign_in, :next_action, :error_code, :error_message) do
        def success?
          success
        end

        def musician
          sign_in&.musician
        end

        def self.success(sign_in:, next_action:)
          new(success: true, sign_in: sign_in, next_action: next_action, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, sign_in: nil, next_action: nil, error_code: error_code, error_message: error_message)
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
        next_action = saved_sign_in.musician.tunebook.empty? ? :show_tunebook : :show_suggestion
        Result.success(sign_in: saved_sign_in, next_action: next_action)
      end
    end
  end
end
