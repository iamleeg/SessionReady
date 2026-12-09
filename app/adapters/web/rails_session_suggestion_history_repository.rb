module Web
  # Driven adapter implementing Practising::Ports::SuggestionHistoryRepository
  # using Rails' encrypted cookie session store, scoped to the active SignIn.
  class RailsSessionSuggestionHistoryRepository < Practising::Ports::SuggestionHistoryRepository
    SESSION_KEY = :practising_suggestion_history

    def initialize(session:)
      @session = session
    end

    def suggested_tune_ids(sign_in_id)
      data = @session[SESSION_KEY]
      return [] unless data.is_a?(Hash) && (data["sign_in_id"] || data[:sign_in_id]) == sign_in_id

      Array(data["tune_ids"] || data[:tune_ids])
    end

    def record_suggestion(sign_in_id, tune_id)
      ids = suggested_tune_ids(sign_in_id)
      ids = ids + [ tune_id ] unless ids.include?(tune_id)
      @session[SESSION_KEY] = { "sign_in_id" => sign_in_id, "tune_ids" => ids }
    end

    def clear(sign_in_id)
      data = @session[SESSION_KEY]
      if data.is_a?(Hash) && (data["sign_in_id"] || data[:sign_in_id]) == sign_in_id
        @session.delete(SESSION_KEY)
      end
    end
  end
end
