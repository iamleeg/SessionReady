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

require "test_helper"

module Web
  class RailsSessionSuggestionHistoryRepositoryTest < ActiveSupport::TestCase
    setup do
      @session = {}
      @repo = RailsSessionSuggestionHistoryRepository.new(session: @session)
    end

    test "returns empty list initially and records unique Tune IDs for a SignIn" do
      assert_equal [], @repo.suggested_tune_ids(10)

      @repo.record_suggestion(10, 1)
      @repo.record_suggestion(10, 2)
      @repo.record_suggestion(10, 1)

      assert_equal [ 1, 2 ], @repo.suggested_tune_ids(10)
    end

    test "isolates history when sign_in_id changes" do
      @repo.record_suggestion(10, 1)
      @repo.record_suggestion(10, 2)

      assert_equal [], @repo.suggested_tune_ids(20)

      @repo.record_suggestion(20, 5)
      assert_equal [ 5 ], @repo.suggested_tune_ids(20)
      assert_equal [], @repo.suggested_tune_ids(10)
    end

    test "clears history only for the matching SignIn" do
      @repo.record_suggestion(10, 1)

      @repo.clear(20)
      assert_equal [ 1 ], @repo.suggested_tune_ids(10)

      @repo.clear(10)
      assert_equal [], @repo.suggested_tune_ids(10)
    end
  end
end
