module Practising
  class Suggestion
    attr_reader :sign_in, :tune

    def initialize(sign_in:, tune:)
      @sign_in = sign_in
      @tune = tune
      check_invariants!
    end

    private

    # OCL invariant from SessionReady model (Practising::Suggestion):
    # - inv: self.signIn.musician.tunebook.tunes->includes(self.tune)
    def check_invariants!
      unless sign_in.is_a?(Authentication::SignIn)
        raise ContractError, "Invariant violated: Suggestion must reference an Authentication::SignIn"
      end

      unless tune.is_a?(Music::Tune)
        raise ContractError, "Invariant violated: Suggestion must reference a Music::Tune"
      end

      tunebook_tunes = sign_in.musician.tunebook.tunes
      included = tunebook_tunes.any? { |t| (!t.id.nil? && t.id == tune.id) || t.title == tune.title }
      unless included
        raise ContractError, "Invariant violated: self.signIn.musician.tunebook.tunes->includes(self.tune)"
      end
    end
  end
end
