module Music
  module Mode
    VALUES = %w[major minor dorian mixolydian lydian phrygian locrian].freeze

    LABELS = {
      "major" => "Major",
      "minor" => "Minor",
      "dorian" => "Dorian",
      "mixolydian" => "Mixolydian",
      "lydian" => "Lydian",
      "phrygian" => "Phrygian",
      "locrian" => "Locrian"
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    def self.options_for_select
      VALUES.map { |v| [ LABELS.fetch(v), v ] }
    end
  end
end
