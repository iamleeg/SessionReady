module Music
  module TunebookSortField
    DEFAULT = "last_practised"
    VALUES = %w[last_practised title key type length confidence].freeze

    def self.valid?(value)
      VALUES.include?(value)
    end
  end
end
