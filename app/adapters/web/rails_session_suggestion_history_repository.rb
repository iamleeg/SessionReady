# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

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
