require "test_helper"

module Authentication
  class SignInTest < ActiveSupport::TestCase
    test "constructs a valid SignIn associated with a Musician" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret")
      sign_in = Authentication::SignIn.new(musician: musician, id: 1)

      assert_equal 1, sign_in.id
      assert_equal musician, sign_in.musician
    end

    test "enforces OCL invariant not self.musician.oclIsUndefined()" do
      assert_raises(Authentication::ContractError) do
        Authentication::SignIn.new(musician: nil)
      end

      assert_raises(Authentication::ContractError) do
        Authentication::SignIn.new(musician: "not-a-musician")
      end
    end
  end
end
