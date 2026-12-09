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
    end
  end
end
