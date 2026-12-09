require "test_helper"

module Web
  class RailsSessionContextRepositoryTest < ActiveSupport::TestCase
    setup do
      @session = {}
      @musician_repo = Persistence::ActiveRecordMusicianRepository.new
      @context_repo = Web::RailsSessionContextRepository.new(
        session: @session,
        musician_repository: @musician_repo
      )
    end

    test "saves, retrieves, and deletes a Context using the Rails session" do
      musician = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      context = Authentication::Context.new(musician: musician)

      saved = @context_repo.save(context)
      assert_not_nil saved.id
      assert_equal musician.id, saved.musician.id
      assert_equal saved.id, @session[Web::RailsSessionContextRepository::SESSION_KEY]["id"]

      current = @context_repo.current
      assert_equal saved.id, current.id
      assert_equal "fiddler", current.musician.username

      found = @context_repo.find_by_id(saved.id)
      assert_equal saved.id, found.id
      assert_nil @context_repo.find_by_id("non-existent-id")

      @context_repo.delete(saved.id)
      assert_nil @context_repo.current
    end

    test "enforces contracts on save" do
      assert_raises(Authentication::ContractError) do
        @context_repo.save("not-a-context")
      end

      unpersisted_musician = Authentication::Musician.new(username: "fiddler", credentials: "digest")
      assert_raises(Authentication::ContractError) do
        @context_repo.save(Authentication::Context.new(musician: unpersisted_musician))
      end
    end
  end
end
