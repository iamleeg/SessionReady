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
