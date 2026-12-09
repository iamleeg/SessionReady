require "securerandom"

module Web
  # Driven adapter implementing Authentication::Ports::SignInRepository
  # using Rails' built-in encrypted cookie session store (ActionDispatch::Request::Session).
  class RailsSessionSignInRepository < Authentication::Ports::SignInRepository
    SESSION_KEY = :authentication_sign_in

    def initialize(session:, musician_repository:)
      @session = session
      @musician_repository = musician_repository
    end

    def save(sign_in)
      unless sign_in.is_a?(Authentication::SignIn)
        raise Authentication::ContractError, "Expected an Authentication::SignIn"
      end

      if sign_in.musician.id.nil?
        raise Authentication::ContractError, "SignIn musician must be persisted"
      end

      sign_in_id = sign_in.id || SecureRandom.uuid
      @session[SESSION_KEY] = {
        "id" => sign_in_id,
        "musician_id" => sign_in.musician.id
      }

      Authentication::SignIn.new(id: sign_in_id, musician: sign_in.musician)
    end

    def current
      data = @session[SESSION_KEY]
      return nil unless data.is_a?(Hash)

      sign_in_id = data["id"] || data[:id]
      musician_id = data["musician_id"] || data[:musician_id]
      return nil if sign_in_id.nil? || musician_id.nil?

      musician = @musician_repository.find_by_id(musician_id)
      return nil unless musician

      Authentication::SignIn.new(id: sign_in_id, musician: musician)
    end

    def find_by_id(id)
      return nil if id.nil?

      active = current
      active && active.id == id ? active : nil
    end

    def delete(id = nil)
      if id.nil? || current&.id == id
        @session.delete(SESSION_KEY)
      end
    end
  end
end
