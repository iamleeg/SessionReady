module Music
  module Ports
    class AbcParser
      ParseResult = Data.define(:success, :attributes, :error_code, :error_message) do
        def success?
          success
        end

        def self.success(attributes:)
          new(success: true, attributes: attributes, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, attributes: nil, error_code: error_code, error_message: error_message)
        end
      end

      def parse(raw_abc)
        raise NotImplementedError
      end
    end
  end
end
