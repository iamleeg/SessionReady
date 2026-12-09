module Authentication
  class Context
    attr_reader :id, :musician

    def initialize(musician:, id: nil)
      @id = id
      @musician = musician
      check_invariants!
    end

    private

    # Structural association from SessionReady model (Context 0..* — 1 Musician)
    def check_invariants!
      unless musician.is_a?(Authentication::Musician)
        raise ContractError, "Invariant violated: Context must be associated with an Authentication::Musician"
      end
    end
  end
end
