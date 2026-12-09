require "test_helper"

module Authentication
  class LogOutMusicianTest < ActiveSupport::TestCase
    class InMemoryContextRepository < Authentication::Ports::ContextRepository
      def initialize(initial_context = nil)
        @records = {}
        @records[initial_context.id] = initial_context if initial_context
      end

      def save(context)
        @records[context.id] = context
      end

      def find_by_id(id)
        @records[id]
      end

      def current
        @records.values.last
      end

      def delete(id = nil)
        if id.nil?
          @records.clear
        else
          @records.delete(id)
        end
      end
    end

    setup do
      @musician = Authentication::Musician.new(
        id: 1,
        username: "fiddler",
        credentials: "hashed:secret123",
        tunebook: Music::Tunebook.new(id: 1, tunes: [])
      )
      @context = Authentication::Context.new(id: "ctx-1", musician: @musician)
    end

    test "basic flow ends the Musician's current Context" do
      repo = InMemoryContextRepository.new(@context)
      use_case = Authentication::LogOutMusician.new(context_repository: repo)

      result = use_case.call

      assert result.success?
      assert_equal "ctx-1", result.ended_context_id
      assert_nil repo.current
      assert_nil repo.find_by_id("ctx-1")
    end

    test "enforces UC15 OCL precondition when no Context exists" do
      repo = InMemoryContextRepository.new(nil)
      use_case = Authentication::LogOutMusician.new(context_repository: repo)

      assert_raises(Authentication::ContractError) do
        use_case.call
      end
    end

    test "enforces Context::end OCL postcondition when a broken repository fails to remove the Context" do
      broken_repo = Class.new(InMemoryContextRepository) do
        def delete(_id = nil)
          # intentionally does not delete
        end
      end.new(@context)

      use_case = Authentication::LogOutMusician.new(context_repository: broken_repo)

      assert_raises(Authentication::ContractError) do
        use_case.call
      end
    end
  end
end
