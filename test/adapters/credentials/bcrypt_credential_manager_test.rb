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
