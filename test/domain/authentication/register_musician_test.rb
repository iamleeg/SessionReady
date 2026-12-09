require "test_helper"

module Authentication
  class RegisterMusicianTest < ActiveSupport::TestCase
    class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
      def initialize
        @records = {}
        @next_id = 1
      end

      def exists_with_username?(username)
        @records.values.any? { |m| m.username == username }
      end

      def find_by_username(username)
        @records.values.find { |m| m.username == username }
      end

      def find_by_id(id)
        @records[id]
      end

      def save(musician)
        id = @next_id
        @next_id += 1
        saved = Authentication::Musician.new(
          id: id,
          username: musician.username,
          credentials: musician.credentials,
          tunebook: Music::Tunebook.new(id: id, tunes: musician.tunebook.tunes.dup)
        )
        @records[id] = saved
      end

      def count
        @records.size
      end
    end

    class InMemoryContextRepository < Authentication::Ports::ContextRepository
      def initialize
        @records = {}
        @next_id = 1
      end

      def save(context)
        id = @next_id
        @next_id += 1
        saved = Authentication::Context.new(id: id, musician: context.musician)
        @records[id] = saved
      end

      def find_by_id(id)
        @records[id]
      end

      def delete(id)
        @records.delete(id)
      end

      def count
        @records.size
      end
    end

    class FakeCredentialManager < Authentication::Ports::CredentialManager
      def hash_credentials(raw_credentials)
        "hashed:#{raw_credentials}"
      end

      def verify_credentials(raw_credentials, digest)
        digest == "hashed:#{raw_credentials}"
      end
    end

    setup do
      @musician_repo = InMemoryMusicianRepository.new
      @context_repo = InMemoryContextRepository.new
      @credential_manager = FakeCredentialManager.new
      @use_case = Authentication::RegisterMusician.new(
        musician_repository: @musician_repo,
        context_repository: @context_repo,
        credential_manager: @credential_manager
      )
    end

    test "basic flow creates a Musician with hashed credentials, empty Tunebook, and a new Context" do
      result = @use_case.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")

      assert result.success?
      assert_nil result.error_code
      assert_instance_of Authentication::Context, result.context
      assert_not_nil result.context.id
      assert_equal "fiddler", result.musician.username
      assert_equal "hashed:secret123", result.musician.credentials
      assert result.musician.tunebook.empty?
      assert_equal 1, @musician_repo.count
      assert_equal 1, @context_repo.count
    end

    test "alternative flow A1 rejects an already taken username" do
      @use_case.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")

      result = @use_case.call(username: "fiddler", credentials: "othersecret", credentials_confirmation: "othersecret")

      assert_not result.success?
      assert_equal :username_taken, result.error_code
      assert_match(/already taken/i, result.error_message)
      assert_nil result.context
      assert_equal 1, @musician_repo.count
      assert_equal 1, @context_repo.count
    end

    test "alternative flow A2 rejects missing username or missing credentials" do
      [
        [ "", "secret123", "secret123" ],
        [ "   ", "secret123", "secret123" ],
        [ "fiddler", "", "" ],
        [ "", "", "" ],
        [ nil, nil, nil ]
      ].each do |username, credentials, confirmation|
        result = @use_case.call(username: username, credentials: credentials, credentials_confirmation: confirmation)

        assert_not result.success?, "Expected failure for username=#{username.inspect}, credentials=#{credentials.inspect}"
        assert_equal :missing_input, result.error_code
        assert_nil result.context
      end

      assert_equal 0, @musician_repo.count
      assert_equal 0, @context_repo.count
    end

    test "alternative flow A3 rejects mismatched password confirmation" do
      result = @use_case.call(
        username: "fiddler",
        credentials: "secret123",
        credentials_confirmation: "different123"
      )

      assert_not result.success?
      assert_equal :credentials_mismatch, result.error_code
      assert_match(/do not match/i, result.error_message)
      assert_nil result.context
      assert_equal 0, @musician_repo.count
      assert_equal 0, @context_repo.count
    end

    test "enforces OCL postcondition contract when a broken repository returns a non-empty Tunebook" do
      broken_musician_repo = Class.new(InMemoryMusicianRepository) do
        def save(musician)
          Authentication::Musician.new(
            id: 99,
            username: musician.username,
            credentials: musician.credentials,
            tunebook: Music::Tunebook.new(tunes: [ Music::Tune.new(title: "Cooley's") ])
          )
        end
      end.new

      use_case = Authentication::RegisterMusician.new(
        musician_repository: broken_musician_repo,
        context_repository: @context_repo,
        credential_manager: @credential_manager
      )

      assert_raises(Authentication::ContractError) do
        use_case.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")
      end
    end
  end
end
