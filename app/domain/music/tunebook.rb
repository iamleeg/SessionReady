module Music
  class Tunebook
    attr_reader :id

    def initialize(tunes: [], id: nil)
      raise ContractError, "tunes must be an Array" unless tunes.is_a?(Array)

      @id = id
      @tunes = tunes.dup.freeze
      check_invariants!
    end

    def tunes
      @tunes
    end

    def empty?
      @tunes.empty?
    end

    def includes_title?(title)
      @tunes.any? { |t| t.title == title }
    end

    private

    # OCL invariant from SessionReady model (Music::Tunebook):
    # - inv: self.tunes->isUnique(t | t.title)
    def check_invariants!
      titles = @tunes.map(&:title)
      if titles.uniq.size != titles.size
        raise ContractError, "Invariant violated: Tunebook.tunes->isUnique(t | t.title)"
      end
    end
  end
end
