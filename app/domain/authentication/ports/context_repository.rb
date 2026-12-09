module Authentication
  module Ports
    class ContextRepository
      def save(context)
        raise NotImplementedError
      end

      def find_by_id(id)
        raise NotImplementedError
      end

      def delete(id)
        raise NotImplementedError
      end
    end
  end
end
