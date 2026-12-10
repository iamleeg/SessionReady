module Practising
  module DisclosureScope
    PREVIEW = "preview"
    FULL = "full"
    VALUES = [ PREVIEW, FULL ].freeze

    def self.valid?(value)
      VALUES.include?(value)
    end
  end
end
