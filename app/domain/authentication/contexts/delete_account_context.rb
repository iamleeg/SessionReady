module Authentication
  module Contexts
    # DCI Context for UC12 — Delete Account.
    # Binds the Musician to AccountOwner and their SignIn to ActiveSignIn, then enacts their collaboration.
    class DeleteAccountContext
      Result = Data.define(:success, :deleted_musician_id) do
        def success?
          success
        end

        def self.success(deleted_musician_id:)
          new(success: true, deleted_musician_id: deleted_musician_id)
        end
      end

      def initialize(sign_in_repository:, musician_repository:, tunebook_repository: nil)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
        @tunebook_repository = tunebook_repository
      end

      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        account_owner = Authentication::Roles::AccountOwner.new(
          current_sign_in.musician,
          musician_repository: @musician_repository,
          tunebook_repository: @tunebook_repository
        )
        active_sign_in = Authentication::Roles::ActiveSignIn.new(
          current_sign_in,
          sign_in_repository: @sign_in_repository
        )

        deleted_id = account_owner.delete_own_account(active_sign_in: active_sign_in)
        Result.success(deleted_musician_id: deleted_id)
      end
    end
  end
end
