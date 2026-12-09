module Music
  class Tunebook
    attr_reader :id

    def initialize(tunes: [], id: nil)
      raise ArgumentError, "tunes must be an Array" unless tunes.is_a?(Array)

      @id = id
      @tunes = tunes.dup.freeze
    end

    def tunes
      @tunes
    end

    def empty?
      @tunes.empty?
    end
  end
end
