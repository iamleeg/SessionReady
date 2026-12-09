require "delegate"

module Authentication
  module Roles
    # DCI Role played by Authentication::SignIn during UC15 (Log Out) and UC12 (Delete Account).
    class ActiveSignIn < SimpleDelegator
      def initialize(sign_in, sign_in_repository:)
        super(sign_in)
        @sign_in_repository = sign_in_repository
      end

      # Enforces SignIn::end OCL postcondition:
      #   SignIn.allInstances()->excludes(self)
      def terminate
        ended_id = id
        @sign_in_repository.delete(ended_id)

        unless @sign_in_repository.find_by_id(ended_id).nil? && @sign_in_repository.current.nil?
          raise ContractError, "Postcondition violated: SignIn.allInstances()->excludes(self)"
        end

        ended_id
      end
    end
  end
end
