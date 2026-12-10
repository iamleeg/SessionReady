module Authentication
  module Contexts
    # DCI Context for UC16 — Change Shortcut Preference.
    # Binds the signed-in Musician Data object to the ShortcutPreferenceHolder Role.
    class ChangeShortcutPreferenceContext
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

      def call(enabled:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        unless [ true, false ].include?(enabled)
          raise ContractError, "Precondition violated: enabled must be a Boolean"
        end

        shortcut_preference_holder = Authentication::Roles::ShortcutPreferenceHolder.new(
          current_sign_in.musician,
          musician_repository: @musician_repository
        )

        Result.success(musician: shortcut_preference_holder.change_shortcut_preference(enabled))
      end
    end
  end
end
