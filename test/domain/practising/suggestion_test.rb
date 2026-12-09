require "test_helper"

module Practising
  class SuggestionTest < ActiveSupport::TestCase
    setup do
      @tune_in_tunebook = Music::Tune.new(id: 1, title: "The Kesh Jig")
      @other_tune = Music::Tune.new(id: 2, title: "Cooley's")
      @tunebook = Music::Tunebook.new(id: 10, tunes: [ @tune_in_tunebook ])
      @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash", tunebook: @tunebook)
      @sign_in = Authentication::SignIn.new(id: 100, musician: @musician)
    end

    test "constructs a valid Suggestion for a Tune in the signed-in Musician's Tunebook" do
      suggestion = Practising::Suggestion.new(sign_in: @sign_in, tune: @tune_in_tunebook)

      assert_equal @sign_in, suggestion.sign_in
      assert_equal @tune_in_tunebook, suggestion.tune
    end

    test "enforces OCL invariant self.signIn.musician.tunebook.tunes->includes(self.tune)" do
      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: @sign_in, tune: @other_tune)
      end
    end

    test "enforces type invariants on sign_in and tune" do
      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: nil, tune: @tune_in_tunebook)
      end

      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: @sign_in, tune: nil)
      end
    end
  end
end
