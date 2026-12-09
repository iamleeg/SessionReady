require "delegate"

module Authentication
  module Roles
    # DCI Role played by Authentication::Musician during UC14 (Update Credentials).
    class CredentialHolder < SimpleDelegator
      def initialize(musician, musician_repository:, credential_manager:)
        super(musician)
        @musician_repository = musician_repository
        @credential_manager = credential_manager
      end

      def valid_current_credentials?(raw_current)
        @credential_manager.verify_credentials(raw_current, credentials)
      end

      # Enforces UC14 & Musician::updateCredentials OCL postconditions:
      #   self.credentials = newCredentials and
      #   s.musician.credentials <> s.musician.credentials@pre and s.musician.credentials.size() > 0
      def replace_credentials(raw_current:, raw_new:)
        previous_digest = credentials
        new_digest = @credential_manager.hash_credentials(raw_new)
        updated_musician = @musician_repository.update_credentials(id, new_digest)

        check_postconditions!(updated_musician, previous_digest, raw_current, raw_new, new_digest)
        updated_musician
      end

      private

      def check_postconditions!(updated_musician, previous_digest, raw_current, raw_new, new_digest)
        unless updated_musician.is_a?(Authentication::Musician) && updated_musician.id == id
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
end
