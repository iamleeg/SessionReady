require "test_helper"

module Practising
  module Contexts
    class SkipSuggestedTuneContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @current_sign_in = sign_in
        end

        def create_for(musician)
          @current_sign_in = Authentication::SignIn.new(id: 1, musician: musician)
        end

        def current
          @current_sign_in
        end

        def clear
          @current_sign_in = nil
        end
      end

      class InMemorySuggestionHistoryRepository < Practising::Ports::SuggestionHistoryRepository
        def initialize(initial = {})
          @store = Hash.new { |h, k| h[k] = [] }.merge(initial)
        end

        def suggested_tune_ids(sign_in_id)
          @store[sign_in_id].dup
        end

        def record_suggestion(sign_in_id, tune_id)
          @store[sign_in_id] << tune_id unless @store[sign_in_id].include?(tune_id)
        end

        def clear(sign_in_id)
          @store.delete(sign_in_id)
        end
      end

      setup do
        @tune_a = Music::Tune.new(id: 1, title: "The Kesh Jig", last_practiced: "2026-12-01T10:00:00Z", confidence: 2)
        @tune_b = Music::Tune.new(id: 2, title: "Cooley's")
        @tunebook = Music::Tunebook.new(id: 3, tunes: [ @tune_a, @tune_b ])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash", tunebook: @tunebook)
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @history_repo = InMemorySuggestionHistoryRepository.new(10 => [ 1 ])
      end

      test "enforces precondition that Musician must be signed in" do
        context = SkipSuggestedTuneContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          suggestion_history_repository: @history_repo
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 1) }
      end

      test "enforces UC07 OCL precondition that Tunebook must contain more than one Tune" do
        single_tunebook = Music::Tunebook.new(id: 3, tunes: [ @tune_a ])
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash", tunebook: single_tunebook)
        sign_in_repo = InMemorySignInRepository.new(Authentication::SignIn.new(id: 10, musician: musician))
        context = SkipSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          suggestion_history_repository: @history_repo
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 1) }
      end

      test "enforces UC07 OCL precondition that Tune must have been suggested in the current SignIn" do
        context = SkipSuggestedTuneContext.new(
          sign_in_repository: @sign_in_repo,
          suggestion_history_repository: InMemorySuggestionHistoryRepository.new
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 1) }
      end

      test "basic flow succeeds without modifying the skipped Tune and keeps it in SuggestionHistory" do
        context = SkipSuggestedTuneContext.new(
          sign_in_repository: @sign_in_repo,
          suggestion_history_repository: @history_repo
        )

        result = context.call(tune_id: 1)

        assert result.success?
        assert_equal @tune_a, result.skipped_tune
        assert_equal "2026-12-01T10:00:00Z", result.skipped_tune.last_practiced
        assert_equal 2, result.skipped_tune.confidence
        assert_equal [ 1 ], @history_repo.suggested_tune_ids(10)
      end
    end
  end
end
