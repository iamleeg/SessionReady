module Music
  module Ports
    class TunebookRepository
      def find_by_id(id)
        raise NotImplementedError
      end

      def add_tune(tunebook_id, tune)
        raise NotImplementedError
      end

      def record_practice(tunebook_id, tune_id, last_practiced:, confidence:)
        raise NotImplementedError
      end
    end
  end
end
