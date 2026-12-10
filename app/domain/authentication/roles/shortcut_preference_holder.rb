require "delegate"

module Authentication
  module Roles
    # DCI Role played by Authentication::Musician during UC16 (Change Shortcut Preference).
    class ShortcutPreferenceHolder < SimpleDelegator
      def initialize(musician, musician_repository:)
        super(musician)
        @musician_repository = musician_repository
      end

      # Enforces Musician::changeShortcutPreference OCL postconditions:
      #   self.shortcutsEnabled = enabled
      #   self.dotsDisplayMode = self.dotsDisplayMode@pre
      def change_shortcut_preference(enabled)
        updated_musician = @musician_repository.update_shortcuts_enabled(id, enabled)

        check_postconditions!(updated_musician, enabled)
        updated_musician
      end

      private

      def check_postconditions!(updated_musician, enabled)
        unless updated_musician.is_a?(Authentication::Musician) && updated_musician.id == id
          raise ContractError, "Postcondition violated: updated Musician must be persisted"
        end

        unless updated_musician.shortcuts_enabled? == enabled
          raise ContractError, "Postcondition violated: self.shortcutsEnabled = enabled"
        end

        unless updated_musician.dots_display_mode == dots_display_mode
          raise ContractError, "Postcondition violated: self.dotsDisplayMode = self.dotsDisplayMode@pre"
        end
      end
    end
  end
end
