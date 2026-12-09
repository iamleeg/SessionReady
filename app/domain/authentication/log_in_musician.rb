module Authentication
  class LogInMusician
    Result = Data.define(:success, :context, :next_action, :error_code, :error_message) do
      def success?
        success
      end

      def musician
        context&.musician
      end

      def self.success(context:, next_action:)
        new(success: true, context: context, next_action: next_action, error_code: nil, error_message: nil)
      end

      def self.failure(error_code:, error_message:)
        new(success: false, context: nil, next_action: nil, error_code: error_code, error_message: error_message)
      end
    end

    def initialize(musician_repository:, context_repository:, credential_manager:)
      @musician_repository = musician_repository
      @context_repository = context_repository
      @credential_manager = credential_manager
    end

    # UC02 — Log In
    #
    # Enforces OCL constraints from the SessionReady model:
    # - A1 (Invalid credentials):
    #     not Authentication::Musician.allInstances()->exists(m | m.username = username and m.credentials = credentials)
    # - Postcondition (Log In):
    #     Context.allInstances()->exists(c |
    #       c.oclIsNew() and not c.musician.oclIsUndefined() and not c.musician.tunebook.oclIsUndefined())
    # - A2 (Empty Tunebook guard):
    #     context.musician.tunebook.tunes->isEmpty() => :show_tunebook (UC09), else => :show_suggestion (UC05)
    def call(username:, credentials:)
      normalized_username = username.to_s.strip
      raw_credentials = credentials.to_s

      musician = normalized_username.empty? ? nil : @musician_repository.find_by_username(normalized_username)

      unless musician && @credential_manager.verify_credentials(raw_credentials, musician.credentials)
        return Result.failure(
          error_code: :invalid_credentials,
          error_message: "Sign-in failed: invalid username or password."
        )
      end

      context = Authentication::Context.new(musician: musician)
      saved_context = @context_repository.save(context)

      check_postconditions!(saved_context, musician)

      next_action = saved_context.musician.tunebook.empty? ? :show_tunebook : :show_suggestion
      Result.success(context: saved_context, next_action: next_action)
    end

    private

    def check_postconditions!(context, expected_musician)
      unless context.is_a?(Authentication::Context) && !context.id.nil?
        raise ContractError, "Postcondition violated: a new persisted Context must exist"
      end

      unless context.musician.is_a?(Authentication::Musician) && context.musician.id == expected_musician.id
        raise ContractError, "Postcondition violated: Context must identify the authenticated Musician"
      end

      unless context.musician.tunebook.is_a?(Music::Tunebook)
        raise ContractError, "Postcondition violated: authenticated Musician's Tunebook must be available"
      end
    end
  end
end
