require "securerandom"

module Web
  # Driven adapter implementing Authentication::Ports::ContextRepository
  # using Rails' built-in encrypted cookie session store (ActionDispatch::Request::Session).
  class RailsSessionContextRepository < Authentication::Ports::ContextRepository
    SESSION_KEY = :authentication_context

    def initialize(session:, musician_repository:)
      @session = session
      @musician_repository = musician_repository
    end

    def save(context)
      unless context.is_a?(Authentication::Context)
        raise Authentication::ContractError, "Expected an Authentication::Context"
      end

      if context.musician.id.nil?
        raise Authentication::ContractError, "Context musician must be persisted"
      end

      context_id = context.id || SecureRandom.uuid
      @session[SESSION_KEY] = {
        "id" => context_id,
        "musician_id" => context.musician.id
      }

      Authentication::Context.new(id: context_id, musician: context.musician)
    end

    def current
      data = @session[SESSION_KEY]
      return nil unless data.is_a?(Hash)

      context_id = data["id"] || data[:id]
      musician_id = data["musician_id"] || data[:musician_id]
      return nil if context_id.nil? || musician_id.nil?

      musician = @musician_repository.find_by_id(musician_id)
      return nil unless musician

      Authentication::Context.new(id: context_id, musician: musician)
    end

    def find_by_id(id)
      return nil if id.nil?

      ctx = current
      ctx && ctx.id == id ? ctx : nil
    end

    def delete(id = nil)
      if id.nil? || current&.id == id
        @session.delete(SESSION_KEY)
      end
    end
  end
end
