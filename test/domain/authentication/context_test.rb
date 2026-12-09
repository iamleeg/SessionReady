require "test_helper"

module Authentication
  class ContextTest < ActiveSupport::TestCase
    test "constructs a valid Context associated with a Musician" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret")
      context = Authentication::Context.new(musician: musician, id: 1)

      assert_equal 1, context.id
      assert_equal musician, context.musician
    end

    test "enforces structural association with Authentication::Musician" do
      assert_raises(Authentication::ContractError) do
        Authentication::Context.new(musician: nil)
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Context.new(musician: "not-a-musician")
      end
    end
  end
end
