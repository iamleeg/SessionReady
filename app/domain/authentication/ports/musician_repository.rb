module Authentication
  module Ports
    class MusicianRepository
      def exists_with_username?(username)
        raise NotImplementedError
      end

      def find_by_username(username)
        raise NotImplementedError
      end

      def find_by_id(id)
        raise NotImplementedError
      end

      def save(musician)
        raise NotImplementedError
      end

      def update_credentials(musician_id, new_credentials)
        raise NotImplementedError
      end

      def update_dots_display_mode(musician_id, mode)
        raise NotImplementedError
      end

      def update_shortcuts_enabled(musician_id, enabled)
        raise NotImplementedError
      end

      def delete(musician_id)
        raise NotImplementedError
      end
    end
  end
end
