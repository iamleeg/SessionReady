module Practising
  module Contexts
    # DCI Context for UC07 — Skip Suggested Tune.
    # Validates UC07 preconditions without recording practice on the skipped Tune;
    # the skipped Tune remains in SuggestionHistory so UC05 selects a different Tune.
    class SkipSuggestedTuneContext
      Result = Data.define(:status, :skipped_tune) do
        def success?
          status == :success
        end

        def self.success(skipped_tune:)
          new(status: :success, skipped_tune: skipped_tune)
        end
      end

      def initialize(sign_in_repository:, suggestion_history_repository:)
        @sign_in_repository = sign_in_repository
        @suggestion_history_repository = suggestion_history_repository
      end

      # Enforces UC07 OCL preconditions:
      # - pre: Practising::Suggestion.allInstances()->notEmpty()
      #        and s.signIn.musician.tunebook.tunes->size() > 1
      def call(tune_id:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        tunebook = current_sign_in.musician.tunebook
        unless tunebook.tunes.size > 1
          raise ContractError, "Precondition violated: Tunebook must contain more than one Tune to skip"
        end

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        unless history.suggested_tune_ids.include?(tune_id)
          raise ContractError, "Precondition violated: Practising::Suggestion.allInstances()->notEmpty() (Tune must be currently suggested)"
        end

        skipped_tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless skipped_tune
          raise ContractError, "Precondition violated: skipped Tune must belong to the Musician's Tunebook"
        end

        Result.success(skipped_tune: skipped_tune)
      end
    end
  end
end
