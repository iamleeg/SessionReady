require "bcrypt"

module Credentials
  class BcryptCredentialManager < Authentication::Ports::CredentialManager
    def initialize(cost: default_cost)
      @cost = cost
    end

    def hash_credentials(raw_credentials)
      unless raw_credentials.is_a?(String) && !raw_credentials.empty?
        raise Authentication::ContractError, "Precondition violated: raw_credentials must be non-empty"
      end

      BCrypt::Password.create(raw_credentials, cost: @cost).to_s
    end

    def verify_credentials(raw_credentials, digest)
      return false if raw_credentials.nil? || raw_credentials.empty? || digest.nil? || digest.empty?

      BCrypt::Password.new(digest) == raw_credentials
    rescue BCrypt::Errors::InvalidHash
      false
    end

    private

    def default_cost
      Rails.env.test? ? BCrypt::Engine::MIN_COST : BCrypt::Engine.cost
    end
  end
end
