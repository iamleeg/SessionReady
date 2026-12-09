require "test_helper"

module Authentication
  class UpdateCredentialsTest < ActiveSupport::TestCase
    class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
      def initialize(musicians = [])
        @records = musicians.index_by(&:id)
      end

      def find_by_id(id)
        @records[id]
      end

      def update_credentials(musician_id, new_credentials)
        musician = @records.fetch(musician_id)
        updated = musician.with_credentials(new_credentials)
        @records[musician_id] = updated
      end
    end

    class InMemoryContextRepository < Authentication::Ports::ContextRepository
      def initialize(context = nil)
        @context = context
      end

      def current
        @context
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
      @musician = Authentication::Musician.new(
        id: 1,
        username: "fiddler",
        credentials: "hashed:oldsecret123",
        tunebook: Music::Tunebook.new(id: 1, tunes: [])
      )
      @context = Authentication::Context.new(id: "ctx-1", musician: @musician)
      @musician_repo = InMemoryMusicianRepository.new([ @musician ])
      @context_repo = InMemoryContextRepository.new(@context)
      @credential_manager = FakeCredentialManager.new
      @use_case = Authentication::UpdateCredentials.new(
        context_repository: @context_repo,
        musician_repository: @musician_repo,
        credential_manager: @credential_manager
      )
    end

    test "basic flow replaces stored credentials and invalidates old credentials" do
      result = @use_case.call(
        current_credentials: "oldsecret123",
        new_credentials: "newsecret456",
        new_credentials_confirmation: "newsecret456"
      )

      assert result.success?
      assert_nil result.error_code
      assert_equal "hashed:newsecret456", result.musician.credentials
      assert @credential_manager.verify_credentials("newsecret456", result.musician.credentials)
      assert_not @credential_manager.verify_credentials("oldsecret123", result.musician.credentials)
      assert_equal "hashed:newsecret456", @musician_repo.find_by_id(1).credentials
    end

    test "alternative flow A1 rejects invalid current credentials without changing stored credentials" do
      result = @use_case.call(
        current_credentials: "wrongpass",
        new_credentials: "newsecret456",
        new_credentials_confirmation: "newsecret456"
      )

      assert_not result.success?
      assert_equal :invalid_current_credentials, result.error_code
      assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
    end

    test "alternative flow A3 rejects missing new credentials" do
      result = @use_case.call(
        current_credentials: "oldsecret123",
        new_credentials: "",
        new_credentials_confirmation: ""
      )

      assert_not result.success?
      assert_equal :missing_input, result.error_code
      assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
    end

    test "alternative flow A3 rejects mismatched new credentials confirmation" do
      result = @use_case.call(
        current_credentials: "oldsecret123",
        new_credentials: "newsecret456",
        new_credentials_confirmation: "different789"
      )

      assert_not result.success?
      assert_equal :credentials_mismatch, result.error_code
      assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
    end

    test "enforces UC14 OCL precondition when no Context exists" do
      use_case = Authentication::UpdateCredentials.new(
        context_repository: InMemoryContextRepository.new(nil),
        musician_repository: @musician_repo,
        credential_manager: @credential_manager
      )

      assert_raises(Authentication::ContractError) do
        use_case.call(
          current_credentials: "oldsecret123",
          new_credentials: "newsecret456",
          new_credentials_confirmation: "newsecret456"
        )
      end
    end

    test "enforces UC14 OCL postcondition when a broken repository fails to persist the new credentials" do
      broken_repo = Class.new(InMemoryMusicianRepository) do
        def update_credentials(musician_id, _new_credentials)
          @records.fetch(musician_id)
        end
      end.new([ @musician ])

      use_case = Authentication::UpdateCredentials.new(
        context_repository: @context_repo,
        musician_repository: broken_repo,
        credential_manager: @credential_manager
      )

      assert_raises(Authentication::ContractError) do
        use_case.call(
          current_credentials: "oldsecret123",
          new_credentials: "newsecret456",
          new_credentials_confirmation: "newsecret456"
        )
      end
    end
  end
end
