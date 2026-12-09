require "test_helper"

module Authentication
  module Contexts
    class LogOutMusicianContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(initial_sign_in = nil)
          @records = {}
          @records[initial_sign_in.id] = initial_sign_in if initial_sign_in
        end

        def find_by_id(id)
          @records[id]
        end

        def current
          @records.values.last
        end

        def delete(id = nil)
          id.nil? ? @records.clear : @records.delete(id)
        end
      end

      setup do
        @musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:secret123",
          tunebook: Music::Tunebook.new(id: 1, tunes: [])
        )
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
      end

      test "basic flow ends the Musician's current SignIn" do
        repo = InMemorySignInRepository.new(@sign_in)
        context = Authentication::Contexts::LogOutMusicianContext.new(sign_in_repository: repo)

        result = context.call

        assert result.success?
        assert_equal "si-1", result.ended_sign_in_id
        assert_nil repo.current
        assert_nil repo.find_by_id("si-1")
      end

      test "enforces UC15 OCL precondition when no SignIn exists" do
        repo = InMemorySignInRepository.new(nil)
        context = Authentication::Contexts::LogOutMusicianContext.new(sign_in_repository: repo)

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end

      test "enforces SignIn::end OCL postcondition when a broken repository fails to remove the SignIn" do
        broken_repo = Class.new(InMemorySignInRepository) do
          def delete(_id = nil)
            # intentionally does not delete
          end
        end.new(@sign_in)

        context = Authentication::Contexts::LogOutMusicianContext.new(sign_in_repository: broken_repo)

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end
    end
  end
end
