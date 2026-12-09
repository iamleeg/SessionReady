module Authentication
  class UpdateCredentials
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

    def initialize(context_repository:, musician_repository:, credential_manager:)
      @context_repository = context_repository
      @musician_repository = musician_repository
      @credential_manager = credential_manager
    end

    # UC14 — Update Credentials
    #
    # Enforces OCL constraints from the SessionReady model:
    # - Precondition (Update Credentials):
    #     Context.allInstances()->notEmpty()
    # - Precondition (Musician::updateCredentials):
    #     currentCredentials = self.credentials and newCredentials.size() > 0
    # - Postcondition (Update Credentials & Musician::updateCredentials):
    #     self.credentials = newCredentials and
    #     c.musician.credentials <> c.musician.credentials@pre and c.musician.credentials.size() > 0
    def call(current_credentials:, new_credentials:, new_credentials_confirmation:)
      current_context = @context_repository.current
      check_context_precondition!(current_context)

      musician = current_context.musician
      previous_digest = musician.credentials
      raw_current = current_credentials.to_s
      raw_new = new_credentials.to_s
      raw_confirmation = new_credentials_confirmation.to_s

      unless @credential_manager.verify_credentials(raw_current, previous_digest)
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

      new_digest = @credential_manager.hash_credentials(raw_new)
      updated_musician = @musician_repository.update_credentials(musician.id, new_digest)

      check_postconditions!(updated_musician, musician, previous_digest, raw_current, raw_new, new_digest)

      Result.success(musician: updated_musician)
    end

    private

    def check_context_precondition!(current_context)
      unless current_context.is_a?(Authentication::Context) && !current_context.id.nil?
        raise ContractError, "Precondition violated: Context.allInstances()->notEmpty() (Musician must be signed in)"
      end
    end

    def check_postconditions!(updated_musician, original_musician, previous_digest, raw_current, raw_new, new_digest)
      unless updated_musician.is_a?(Authentication::Musician) && updated_musician.id == original_musician.id
        raise ContractError, "Postcondition violated: updated Musician must be persisted"
      end

      unless updated_musician.credentials == new_digest && updated_musician.credentials.size > 0
        raise ContractError, "Postcondition violated: Musician.credentials must equal newCredentials and be non-empty"
      end

      unless @credential_manager.verify_credentials(raw_new, updated_musician.credentials)
        raise ContractError, "Postcondition violated: system must recognise the new credentials"
      end

      if raw_new != raw_current
        if updated_musician.credentials == previous_digest || @credential_manager.verify_credentials(raw_current, updated_musician.credentials)
          raise ContractError, "Postcondition violated: system must no longer recognise the old credentials"
        end
      end
    end
  end
end
