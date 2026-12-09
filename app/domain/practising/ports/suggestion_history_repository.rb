module Practising
  module Ports
    class SuggestionHistoryRepository
      def suggested_tune_ids(sign_in_id)
        raise NotImplementedError
      end

      def record_suggestion(sign_in_id, tune_id)
        raise NotImplementedError
      end

      def clear(sign_in_id)
        raise NotImplementedError
      end
    end
  end
end
