module Authentication
  class LogOutMusician
    Result = Data.define(:success, :ended_context_id) do
      def success?
        success
      end

      def self.success(ended_context_id:)
        new(success: true, ended_context_id: ended_context_id)
      end
    end

    def initialize(context_repository:)
      @context_repository = context_repository
    end

    # UC15 — Log Out
    #
    # Enforces OCL constraints from the SessionReady model:
    # - Precondition (Log Out):
    #     Context.allInstances()->notEmpty()
    # - Postcondition (Context::end):
    #     Context.allInstances()->excludes(self)
    def call
      current_context = @context_repository.current
      check_preconditions!(current_context)

      ended_id = current_context.id
      @context_repository.delete(ended_id)

      check_postconditions!(ended_id)

      Result.success(ended_context_id: ended_id)
    end

    private

    def check_preconditions!(current_context)
      unless current_context.is_a?(Authentication::Context) && !current_context.id.nil?
        raise ContractError, "Precondition violated: Context.allInstances()->notEmpty() (Musician must be signed in)"
      end
    end

    def check_postconditions!(ended_id)
      unless @context_repository.find_by_id(ended_id).nil? && @context_repository.current.nil?
        raise ContractError, "Postcondition violated: Context.allInstances()->excludes(self)"
      end
    end
  end
end
