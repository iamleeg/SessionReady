require "test_helper"

module Authentication
  class LogInMusicianTest < ActiveSupport::TestCase
    class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
      def initialize(musicians = [])
        @records = musicians.index_by(&:id)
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
        @records[musician.id] = musician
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

      def current
        @records.values.last
      end

      def delete(id = nil)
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
      @musician_with_tunes = Authentication::Musician.new(
        id: 1,
        username: "fiddler",
        credentials: "hashed:secret123",
        tunebook: Music::Tunebook.new(id: 1, tunes: [ Music::Tune.new(id: 1, title: "The Kesh Jig") ])
      )
      @musician_empty_tunebook = Authentication::Musician.new(
        id: 2,
        username: "piper",
        credentials: "hashed:secret456",
        tunebook: Music::Tunebook.new(id: 2, tunes: [])
      )
      @musician_repo = InMemoryMusicianRepository.new([ @musician_with_tunes, @musician_empty_tunebook ])
      @context_repo = InMemoryContextRepository.new
      @credential_manager = FakeCredentialManager.new
      @use_case = Authentication::LogInMusician.new(
        musician_repository: @musician_repo,
        context_repository: @context_repo,
        credential_manager: @credential_manager
      )
    end

    test "basic flow signs in Musician with Tunes, creates Context, and directs to Suggestion" do
      result = @use_case.call(username: "fiddler", credentials: "secret123")

      assert result.success?
      assert_nil result.error_code
      assert_equal :show_suggestion, result.next_action
      assert_instance_of Authentication::Context, result.context
      assert_not_nil result.context.id
      assert_equal "fiddler", result.musician.username
      assert_equal 1, @context_repo.count
    end

    test "alternative flow A2 signs in Musician with empty Tunebook and directs to Tunebook" do
      result = @use_case.call(username: "piper", credentials: "secret456")

      assert result.success?
      assert_equal :show_tunebook, result.next_action
      assert_equal "piper", result.musician.username
      assert result.musician.tunebook.empty?
      assert_equal 1, @context_repo.count
    end

    test "alternative flow A1 rejects invalid username, wrong password, or blank input" do
      [
        [ "fiddler", "wrongpassword" ],
        [ "unknown", "secret123" ],
        [ "", "secret123" ],
        [ "fiddler", "" ],
        [ nil, nil ]
      ].each do |username, credentials|
        result = @use_case.call(username: username, credentials: credentials)

        assert_not result.success?, "Expected failure for username=#{username.inspect}"
        assert_equal :invalid_credentials, result.error_code
        assert_nil result.context
        assert_nil result.next_action
      end

      assert_equal 0, @context_repo.count
    end

    test "enforces UC02 OCL postcondition when a broken ContextRepository returns an unpersisted Context" do
      broken_context_repo = Class.new(InMemoryContextRepository) do
        def save(context)
          Authentication::Context.new(id: nil, musician: context.musician)
        end
      end.new

      use_case = Authentication::LogInMusician.new(
        musician_repository: @musician_repo,
        context_repository: broken_context_repo,
        credential_manager: @credential_manager
      )

      assert_raises(Authentication::ContractError) do
        use_case.call(username: "fiddler", credentials: "secret123")
      end
    end
  end
end
