module Authentication
  module Ports
    class CredentialManager
      def hash_credentials(raw_credentials)
        raise NotImplementedError
      end

      def verify_credentials(raw_credentials, digest)
        raise NotImplementedError
      end
    end
  end
end
