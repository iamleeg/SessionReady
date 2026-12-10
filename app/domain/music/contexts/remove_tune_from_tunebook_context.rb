module Music
  module Contexts
    # DCI Context for UC11 — Remove Tune.
    # Binds the signed-in Musician's Tunebook to the TunebookCollection role.
    class RemoveTuneFromTunebookContext
      Result = Data.define(:status, :removed_tune) do
        def success?
          status == :success
        end

        def self.success(removed_tune:)
          new(status: :success, removed_tune: removed_tune)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
      end

      # Enforces UC11 OCL preconditions:
      # - pre: Authentication::SignIn.allInstances()->exists(s | s.musician.tunebook.tunes->notEmpty())
      # - pre: Tunebook contains the Tune to be removed
      def call(tune_id:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        tunebook = current_sign_in.musician.tunebook
        tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless tune
          raise ContractError, "Precondition violated: Tunebook must contain the Tune to be removed"
        end

        collection = Music::Roles::TunebookCollection.new(
          tunebook,
          tunebook_repository: @tunebook_repository
        )
        removed = collection.remove_tune(tune)
        Result.success(removed_tune: removed)
      end
    end
  end
end
