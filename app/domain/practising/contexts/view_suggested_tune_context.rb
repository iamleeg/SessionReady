module Practising
  module Contexts
    # DCI Context for UC05 — View Suggested Tune.
    # Binds the Musician's Tunebook to PracticeCandidatePool and their SignIn to SuggestionHistory.
    class ViewSuggestedTuneContext
      Result = Data.define(:status, :suggestion) do
        def success?
          status == :success
        end

        def empty_tunebook?
          status == :empty_tunebook
        end

        def tune
          suggestion&.tune
        end

        def self.success(suggestion:)
          new(status: :success, suggestion: suggestion)
        end

        def self.empty_tunebook
          new(status: :empty_tunebook, suggestion: nil)
        end
      end

      def initialize(sign_in_repository:, suggestion_history_repository:, rng: Random.new, clock: -> { Time.now })
        @sign_in_repository = sign_in_repository
        @suggestion_history_repository = suggestion_history_repository
        @rng = rng
        @clock = clock
      end

      # Enforces UC05 OCL pre and postconditions:
      # - pre:  SignIn.allInstances()->notEmpty()
      # - post: tunebook.tunes->isEmpty() or Suggestion references a Tune in the Musician's Tunebook
      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        tunebook = current_sign_in.musician.tunebook
        return Result.empty_tunebook if tunebook.empty?

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        pool = Practising::Roles::PracticeCandidatePool.new(
          tunebook,
          rng: @rng,
          now: @clock.call
        )

        selected_tune, reset_needed = pool.select_weighted_tune(excluding_ids: history.suggested_tune_ids)
        history.reset! if reset_needed
        history.record(selected_tune.id) unless selected_tune.id.nil?

        suggestion = Practising::Suggestion.new(sign_in: current_sign_in, tune: selected_tune)
        Result.success(suggestion: suggestion)
      end
    end
  end
end
