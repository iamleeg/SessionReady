require "test_helper"

module Web
  class RailsSessionSignInRepositoryTest < ActiveSupport::TestCase
    setup do
      @session = {}
      @musician_repo = Persistence::ActiveRecordMusicianRepository.new
      @sign_in_repo = Web::RailsSessionSignInRepository.new(
        session: @session,
        musician_repository: @musician_repo
      )
    end

    test "saves, retrieves, and deletes a SignIn using the Rails session" do
      musician = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      sign_in = Authentication::SignIn.new(musician: musician)

      saved = @sign_in_repo.save(sign_in)
      assert_not_nil saved.id
      assert_equal musician.id, saved.musician.id
      assert_equal saved.id, @session[Web::RailsSessionSignInRepository::SESSION_KEY]["id"]

      current = @sign_in_repo.current
      assert_equal saved.id, current.id
      assert_equal "fiddler", current.musician.username

      found = @sign_in_repo.find_by_id(saved.id)
      assert_equal saved.id, found.id
      assert_nil @sign_in_repo.find_by_id("non-existent-id")

      @sign_in_repo.delete(saved.id)
      assert_nil @sign_in_repo.current
    end

    test "enforces contracts on save" do
      assert_raises(Authentication::ContractError) do
        @sign_in_repo.save("not-a-sign-in")
      end

      unpersisted_musician = Authentication::Musician.new(username: "fiddler", credentials: "digest")
      assert_raises(Authentication::ContractError) do
        @sign_in_repo.save(Authentication::SignIn.new(musician: unpersisted_musician))
      end
    end
  end
end
