module Authentication
  module Contexts
    # DCI Context for UC15 — Log Out.
    # Binds the current SignIn Data object to the ActiveSignIn Role and terminates it.
    class LogOutMusicianContext
      Result = Data.define(:success, :ended_sign_in_id) do
        def success?
          success
        end

        def self.success(ended_sign_in_id:)
          new(success: true, ended_sign_in_id: ended_sign_in_id)
        end
      end

      def initialize(sign_in_repository:)
        @sign_in_repository = sign_in_repository
      end

      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        active_sign_in = Authentication::Roles::ActiveSignIn.new(
          current_sign_in,
          sign_in_repository: @sign_in_repository
        )

        ended_id = active_sign_in.terminate
        Result.success(ended_sign_in_id: ended_id)
      end
    end
  end
end
