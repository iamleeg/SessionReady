module Practising
  module Contexts
    # DCI Context for UC06 — Record Practice.
    # Binds the Musician's SignIn to SuggestionHistory and the suggested Tune to PracticedTune.
    class RecordPracticeContext
      Result = Data.define(:status, :tune) do
        def success?
          status == :success
        end

        def self.success(tune:)
          new(status: :success, tune: tune)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, suggestion_history_repository:, clock: -> { Time.now })
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @suggestion_history_repository = suggestion_history_repository
        @clock = clock
      end

      # Enforces UC06 OCL precondition:
      # - pre: Practising::Suggestion.allInstances()->notEmpty()
      #        (Musician is signed in and the Tune was suggested in the current SignIn)
      def call(tune_id:, confidence: nil)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        unless history.suggested_tune_ids.include?(tune_id)
          raise ContractError, "Precondition violated: Practising::Suggestion.allInstances()->notEmpty() (Tune must be currently suggested)"
        end

        tunebook = current_sign_in.musician.tunebook
        tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless tune
          raise ContractError, "Precondition violated: suggested Tune must belong to the Musician's Tunebook"
        end

        practiced_tune = Practising::Roles::PracticedTune.new(
          tune,
          tunebook_id: tunebook.id,
          tunebook_repository: @tunebook_repository
        )

        practiced_at = @clock.call.utc.iso8601
        updated_tune = practiced_tune.record_practice(practiced_at: practiced_at, confidence: confidence)
        Result.success(tune: updated_tune)
      end
    end
  end
end
