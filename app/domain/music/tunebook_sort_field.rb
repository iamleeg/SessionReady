module Music
  module TunebookSortField
    DEFAULT = "last_practiced"
    VALUES = %w[last_practiced title key type length confidence].freeze

    def self.valid?(value)
      VALUES.include?(value)
    end
  end
end
