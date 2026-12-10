# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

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
