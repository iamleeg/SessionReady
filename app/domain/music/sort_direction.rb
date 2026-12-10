module Music
  module SortDirection
    DEFAULT = "asc"
    VALUES = %w[asc desc].freeze

    def self.valid?(value)
      VALUES.include?(value)
    end
  end
end
