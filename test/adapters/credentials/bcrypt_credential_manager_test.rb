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

require "test_helper"

module Credentials
  class BcryptCredentialManagerTest < ActiveSupport::TestCase
    setup do
      @manager = Credentials::BcryptCredentialManager.new
    end

    test "hashes credentials so digest is not plaintext and verifies correctly" do
      digest = @manager.hash_credentials("secret123")

      assert_not_equal "secret123", digest
      assert @manager.verify_credentials("secret123", digest)
      assert_not @manager.verify_credentials("wrong-secret", digest)
      assert_not @manager.verify_credentials("secret123", "not-a-valid-bcrypt-hash")
    end

    test "enforces precondition that raw credentials must be non-empty" do
      assert_raises(Authentication::ContractError) do
        @manager.hash_credentials("")
      end

      assert_raises(Authentication::ContractError) do
        @manager.hash_credentials(nil)
      end
    end
  end
end
