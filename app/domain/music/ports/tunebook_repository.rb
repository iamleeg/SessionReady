module Music
  module Ports
    class TunebookRepository
      Page = Data.define(:tunes, :total_count, :page, :per_page, :total_pages)

      def find_by_id(id)
        raise NotImplementedError
      end

      def add_tune(tunebook_id, tune)
        raise NotImplementedError
      end

      def record_practice(tunebook_id, tune_id, last_practiced:, confidence:)
        raise NotImplementedError
      end

      def list_tunes(tunebook_id, sort_by:, direction:, page:, per_page:)
        raise NotImplementedError
      end

      def remove_tune(tunebook_id, tune_id)
        raise NotImplementedError
      end

      def update_tune(tunebook_id, tune)
        raise NotImplementedError
      end
    end
  end
end
