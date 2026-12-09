require "delegate"

module Practising
  module Roles
    # DCI Role played by Authentication::SignIn during UC05 (View Suggested Tune).
    class SuggestionHistory < SimpleDelegator
      def initialize(sign_in, history_repository:)
        super(sign_in)
        @history_repository = history_repository
      end

      def suggested_tune_ids
        @history_repository.suggested_tune_ids(id)
      end

      def record(tune_id)
        @history_repository.record_suggestion(id, tune_id)
      end

      def reset!
        @history_repository.clear(id)
      end
    end
  end
end
