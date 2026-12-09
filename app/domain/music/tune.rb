module Music
  class Tune
    attr_reader :id, :title

    def initialize(title:, id: nil)
      @id = id
      @title = title
    end
  end
end
