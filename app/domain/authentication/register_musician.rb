module Authentication
  class RegisterMusician
    Result = Data.define(:success, :context, :error_code, :error_message) do
      def success?
        success
      end

      def musician
        context&.musician
      end

      def self.success(context:)
        new(success: true, context: context, error_code: nil, error_message: nil)
      end

      def self.failure(error_code:, error_message:)
        new(success: false, context: nil, error_code: error_code, error_message: error_message)
      end
    end

    def initialize(musician_repository:, context_repository:, credential_manager:)
      @musician_repository = musician_repository
      @context_repository = context_repository
      @credential_manager = credential_manager
    end

    # UC01 — Register
    #
    # Enforces OCL constraints from the SessionReady model:
    # - A2 (Missing input): username.size() > 0 and credentials.size() > 0
    # - A3 (Confirmation): credentials == credentials_confirmation
    # - A1 (Uniqueness inv): Authentication::Musician.allInstances()->isUnique(m | m.username)
    # - Postcondition (Register):
    #     Context.allInstances()->exists(c |
    #       c.oclIsNew() and c.musician.oclIsNew() and c.musician.tunebook.tunes->isEmpty())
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
        credentials: credential_digest,
        tunebook: Music::Tunebook.new
      )
      saved_musician = @musician_repository.save(musician)

      context = Authentication::Context.new(musician: saved_musician)
      saved_context = @context_repository.save(context)

      check_postconditions!(saved_context, normalized_username)

      Result.success(context: saved_context)
    end

    private

    def check_postconditions!(context, expected_username)
      unless context.is_a?(Authentication::Context) && !context.id.nil?
        raise ContractError, "Postcondition violated: a new persisted Context must exist"
      end

      musician = context.musician
      unless musician.is_a?(Authentication::Musician) && !musician.id.nil? && musician.username == expected_username
        raise ContractError, "Postcondition violated: Context must reference the newly created Musician"
      end

      unless musician.tunebook.is_a?(Music::Tunebook) && musician.tunebook.empty?
        raise ContractError, "Postcondition violated: newly created Musician must have an empty Tunebook"
      end
    end
  end
end
