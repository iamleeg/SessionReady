require "delegate"

module Authentication
  module Roles
    # DCI Role played by Authentication::Musician during UC02 (Log In).
    class AuthenticatingMusician < SimpleDelegator
      def initialize(musician, sign_in_repository:, credential_manager:)
        super(musician)
        @sign_in_repository = sign_in_repository
        @credential_manager = credential_manager
      end

      def valid_credentials?(raw_credentials)
        @credential_manager.verify_credentials(raw_credentials, credentials)
      end

      # Enforces UC02 OCL postcondition:
      #   SignIn.allInstances()->exists(s |
      #     s.oclIsNew() and not s.musician.oclIsUndefined() and not s.musician.tunebook.oclIsUndefined())
      def establish_sign_in
        sign_in = Authentication::SignIn.new(musician: __getobj__)
        saved_sign_in = @sign_in_repository.save(sign_in)

        check_postconditions!(saved_sign_in)
        saved_sign_in
      end

      private

      def check_postconditions!(sign_in)
        unless sign_in.is_a?(Authentication::SignIn) && !sign_in.id.nil?
          raise ContractError, "Postcondition violated: a new persisted SignIn must exist"
        end

        unless sign_in.musician.is_a?(Authentication::Musician) && sign_in.musician.id == id
          raise ContractError, "Postcondition violated: SignIn must identify the authenticated Musician"
        end

        unless sign_in.musician.tunebook.is_a?(Music::Tunebook)
          raise ContractError, "Postcondition violated: authenticated Musician's Tunebook must be available"
        end
      end
    end
  end
end
