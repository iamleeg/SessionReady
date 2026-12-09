module Authentication
  module Ports
    class SignInRepository
      def save(sign_in)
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
