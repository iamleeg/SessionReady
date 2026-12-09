module Authentication
  class SignIn
    attr_reader :id, :musician

    def initialize(musician:, id: nil)
      @id = id
      @musician = musician
      check_invariants!
    end

    private

    # OCL invariant from SessionReady model (Authentication::SignIn):
    # - inv: not self.musician.oclIsUndefined()
    def check_invariants!
      unless musician.is_a?(Authentication::Musician)
        raise ContractError, "Invariant violated: SignIn must be associated with an Authentication::Musician"
      end
    end
  end
end
