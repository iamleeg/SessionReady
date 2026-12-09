module Authentication
  module Ports
    class ContextRepository
      def save(context)
        raise NotImplementedError
      end

      def find_by_id(id)
        raise NotImplementedError
      end

      def current
        raise NotImplementedError
      end

      def delete(id = nil)
        raise NotImplementedError
      end
    end
  end
end
