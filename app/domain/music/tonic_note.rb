module Music
  module TonicNote
    VALUES = %w[A Bb B C CSharp D Eb E F FSharp G Ab].freeze

    LABELS = {
      "A" => "A",
      "Bb" => "Bb",
      "B" => "B",
      "C" => "C",
      "CSharp" => "C#",
      "D" => "D",
      "Eb" => "Eb",
      "E" => "E",
      "F" => "F",
      "FSharp" => "F#",
      "G" => "G",
      "Ab" => "Ab"
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    def self.options_for_select
      VALUES.map { |v| [ LABELS.fetch(v), v ] }
    end
  end
end
