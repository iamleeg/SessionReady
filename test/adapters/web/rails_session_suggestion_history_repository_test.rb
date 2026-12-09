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
