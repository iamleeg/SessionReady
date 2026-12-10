module Authentication
  module Contexts
    class UpdateProfilePreferencesContext
      Result = Data.define(:status, :musician) do
        def success?
          status == :success
        end

        def self.success(musician:)
          new(status: :success, musician: musician)
        end
      end

      def initialize(sign_in_repository:, musician_repository:)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
      end

      def call(dots_display_mode:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        unless DotsDisplayMode.valid?(dots_display_mode)
          raise ContractError, "Precondition violated: dots_display_mode must be a valid DotsDisplayMode"
        end

        updated = @musician_repository.update_dots_display_mode(current_sign_in.musician.id, dots_display_mode)
        Result.success(musician: updated)
      end
    end
  end
end
