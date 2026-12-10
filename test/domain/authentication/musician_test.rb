require "test_helper"

module Authentication
  class MusicianTest < ActiveSupport::TestCase
    test "constructs a valid Musician with an empty Tunebook by default" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret")

      assert_equal "fiddler", musician.username
      assert_equal "hashed-secret", musician.credentials
      assert_instance_of Music::Tunebook, musician.tunebook
      assert musician.tunebook.empty?
    end

    test "enforces OCL invariant username.size() > 0" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "", credentials: "hashed-secret")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "   ", credentials: "hashed-secret")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: nil, credentials: "hashed-secret")
      end
    end

    test "enforces OCL invariant credentials.size() > 0" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: "")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: nil)
      end
    end

    test "enforces structural 1..1 association with Music::Tunebook" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret", tunebook: nil)
      end
    end

    test "has Shortcuts enabled by default" do
      assert Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret").shortcuts_enabled?
    end

    test "enforces that shortcutsEnabled is a Boolean" do
      [ nil, "false", 1 ].each do |value|
        assert_raises(Authentication::ContractError) do
          Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret", shortcuts_enabled: value)
        end
      end
    end

    test "keeps its shortcut preference when its credentials change" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "old", shortcuts_enabled: false)

      assert_not musician.with_credentials("new").shortcuts_enabled?
    end
  end
end
