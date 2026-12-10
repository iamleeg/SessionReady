module Authentication
  module DotsDisplayMode
    DEFAULT = "sheet_music"
    VALUES = %w[sheet_music abc].freeze
    LABELS = {
      "sheet_music" => "Sheet Music",
      "abc" => "ABC Notation"
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end
  end
end
