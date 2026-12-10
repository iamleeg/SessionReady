require "test_helper"

module Persistence
  class ActiveRecordRepositoriesTest < ActiveSupport::TestCase
    setup do
      @musician_repo = Persistence::ActiveRecordMusicianRepository.new
      @sign_in_repo = Persistence::ActiveRecordSignInRepository.new(musician_repository: @musician_repo)
    end

    test "saves and retrieves a Musician with an empty Tunebook" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "bcrypt-digest")
      saved = @musician_repo.save(musician)

      assert_not_nil saved.id
      assert_equal "fiddler", saved.username
      assert_equal "bcrypt-digest", saved.credentials
      assert saved.tunebook.empty?
      assert @musician_repo.exists_with_username?("fiddler")
      assert_not @musician_repo.exists_with_username?("piper")

      found = @musician_repo.find_by_username("fiddler")
      assert_equal saved.id, found.id
      assert found.tunebook.empty?
    end

    test "enforces uniqueness invariant on username at persistence layer" do
      @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest-1"))

      assert_raises(Authentication::ContractError) do
        @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest-2"))
      end
    end

    test "saves, finds, and deletes a SignIn associated with a Musician" do
      saved_musician = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      sign_in = Authentication::SignIn.new(musician: saved_musician)

      saved_sign_in = @sign_in_repo.save(sign_in)
      assert_not_nil saved_sign_in.id
      assert_equal saved_musician.id, saved_sign_in.musician.id

      found = @sign_in_repo.find_by_id(saved_sign_in.id)
      assert_equal saved_sign_in.id, found.id
      assert_equal "piper", found.musician.username
      assert found.musician.tunebook.empty?

      @sign_in_repo.delete(saved_sign_in.id)
      assert_nil @sign_in_repo.find_by_id(saved_sign_in.id)
    end

    test "adds tunes to a Tunebook and loads them when fetching the Musician" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved_musician = @musician_repo.save(Authentication::Musician.new(username: "fluter", credentials: "digest"))

      saved_tune = tunebook_repo.add_tune(
        saved_musician.tunebook.id,
        Music::Tune.new(
          title: "The Kesh Jig",
          key_tonic: "G",
          key_mode: "major",
          tune_type: "jig",
          beats_per_bar: 6,
          beat_unit: 8,
          length: 32,
          dots: "G3 GAB|ABA ABd|"
        )
      )
      assert_not_nil saved_tune.id
      assert_equal "The Kesh Jig", saved_tune.title
      assert_equal "G", saved_tune.key_tonic
      assert_equal "major", saved_tune.key_mode
      assert_equal "jig", saved_tune.tune_type
      assert_equal 6, saved_tune.beats_per_bar
      assert_equal 8, saved_tune.beat_unit
      assert_equal 32, saved_tune.length

      reloaded = @musician_repo.find_by_username("fluter")
      assert_not reloaded.tunebook.empty?
      assert_equal [ "The Kesh Jig" ], reloaded.tunebook.tunes.map(&:title)

      assert_raises(Music::ContractError) do
        tunebook_repo.add_tune(saved_musician.tunebook.id, Music::Tune.new(title: "The Kesh Jig"))
      end
    end

    test "updates a Musician's stored credentials and enforces non-empty contract" do
      saved = @musician_repo.save(Authentication::Musician.new(username: "banjo", credentials: "old-digest"))

      updated = @musician_repo.update_credentials(saved.id, "new-digest")
      assert_equal "new-digest", updated.credentials
      assert_equal "new-digest", @musician_repo.find_by_id(saved.id).credentials

      assert_raises(Authentication::ContractError) do
        @musician_repo.update_credentials(saved.id, "")
      end
    end

    test "deletes a Musician along with their Tunebook and Tunes" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "bodhran", credentials: "digest"))
      tunebook_repo.add_tune(saved.tunebook.id, Music::Tune.new(title: "The Morrison's Jig"))

      @musician_repo.delete(saved.id)

      assert_nil @musician_repo.find_by_id(saved.id)
      assert_not @musician_repo.exists_with_username?("bodhran")
      assert_nil tunebook_repo.find_by_id(saved.tunebook.id)
    end

    test "records Last Practiced and Confidence for a Tune in a Tunebook" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      tune = tunebook_repo.add_tune(saved.tunebook.id, Music::Tune.new(title: "The Kesh Jig"))

      updated = tunebook_repo.record_practice(
        saved.tunebook.id,
        tune.id,
        last_practiced: "2026-12-10T09:30:00Z",
        confidence: 3
      )

      assert_equal "2026-12-10T09:30:00Z", updated.last_practiced
      assert_equal 3, updated.confidence

      reloaded = tunebook_repo.find_by_id(saved.tunebook.id).tunes.first
      assert_equal "2026-12-10T09:30:00Z", reloaded.last_practiced
      assert_equal 3, reloaded.confidence
    end
  end
end
