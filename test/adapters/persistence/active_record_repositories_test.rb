# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

require "test_helper"

module Persistence
  class ActiveRecordRepositoriesTest < ActiveSupport::TestCase
    setup do
      @musician_repo = Persistence::ActiveRecordMusicianRepository.new
      @sign_in_repo = Persistence::ActiveRecordSignInRepository.new(musician_repository: @musician_repo)
      @tunebooks = Persistence::ActiveRecordTunebookRepository.new
    end

    # The Musician's own Tunebook, which registration (Music::TunebookHoldings) would have provisioned.
    def tunebook_for(musician)
      @tunebooks.find_for_owner(musician.id) || @tunebooks.create_for_owner(musician.id)
    end

    test "saves and retrieves a Musician" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "bcrypt-digest")
      saved = @musician_repo.save(musician)

      assert_not_nil saved.id
      assert_equal "fiddler", saved.username
      assert_equal "bcrypt-digest", saved.credentials
      assert @musician_repo.exists_with_username?("fiddler")
      assert_not @musician_repo.exists_with_username?("piper")

      found = @musician_repo.find_by_username("fiddler")
      assert_equal saved.id, found.id
    end

    test "enforces uniqueness invariant on username at persistence layer" do
      @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest-1"))

      assert_raises(Authentication::ContractError) do
        @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest-2"))
      end
    end

    test "stores each Musician's shortcut preference independently of other Musicians and preferences" do
      fiddler = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      piper = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      assert fiddler.shortcuts_enabled?

      @musician_repo.update_dots_display_mode(fiddler.id, "abc")
      assert_not @musician_repo.update_shortcuts_enabled(fiddler.id, false).shortcuts_enabled?
      assert_equal "abc", @musician_repo.find_by_id(fiddler.id).dots_display_mode
      assert @musician_repo.find_by_id(piper.id).shortcuts_enabled?

      @musician_repo.update_dots_display_mode(fiddler.id, "sheet_music")
      assert_not @musician_repo.find_by_username("fiddler").shortcuts_enabled?
      assert @musician_repo.update_shortcuts_enabled(fiddler.id, true).shortcuts_enabled?
    end

    test "never saves a new Musician as an Administrator, because that is decided outside SessionReady" do
      saved = @musician_repo.save(Authentication::Musician.new(username: "admin", credentials: "digest", administrator: true))

      assert_not saved.administrator?
      assert_not MusicianRecord.find(saved.id).administrator
    end

    test "loads whether a Musician is an Administrator" do
      saved = @musician_repo.save(Authentication::Musician.new(username: "admin", credentials: "digest"))
      MusicianRecord.find(saved.id).update!(administrator: true)

      assert @musician_repo.find_by_id(saved.id).administrator?
      assert @musician_repo.find_by_username("admin").administrator?
    end

    test "counts every Musician who has an account" do
      assert_equal 0, @musician_repo.count

      fiddler = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      assert_equal 2, @musician_repo.count

      @musician_repo.delete(fiddler.id)
      assert_equal 1, @musician_repo.count
    end

    test "saves a new Musician's shortcut preference" do
      saved = @musician_repo.save(
        Authentication::Musician.new(username: "fiddler", credentials: "digest", shortcuts_enabled: false)
      )

      assert_not @musician_repo.find_by_id(saved.id).shortcuts_enabled?
    end

    test "refuses to store a shortcut preference that isn't a Boolean" do
      saved = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))

      assert_raises(Authentication::ContractError) { @musician_repo.update_shortcuts_enabled(saved.id, nil) }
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

      @sign_in_repo.delete(saved_sign_in.id)
      assert_nil @sign_in_repo.find_by_id(saved_sign_in.id)
    end

    test "deletes a Musician's other SignIns without touching those of other Musicians" do
      fiddler = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      piper = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      kept, other = Array.new(2) { @sign_in_repo.save(Authentication::SignIn.new(musician: fiddler)) }
      unrelated = @sign_in_repo.save(Authentication::SignIn.new(musician: piper))

      @sign_in_repo.delete_others(kept)

      assert_not_nil @sign_in_repo.find_by_id(kept.id)
      assert_nil @sign_in_repo.find_by_id(other.id)
      assert_not_nil @sign_in_repo.find_by_id(unrelated.id)
    end

    test "adds tunes to a Tunebook and loads them when finding the Musician's Tunebook" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved_musician = @musician_repo.save(Authentication::Musician.new(username: "fluter", credentials: "digest"))

      saved_tune = tunebook_repo.add_tune(
        tunebook_for(saved_musician).id,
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

      reloaded = @tunebooks.find_for_owner(saved_musician.id)
      assert_not reloaded.empty?
      assert_equal [ "The Kesh Jig" ], reloaded.tunes.map(&:title)

      assert_raises(Music::ContractError) do
        tunebook_repo.add_tune(tunebook_for(saved_musician).id, Music::Tune.new(title: "The Kesh Jig"))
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

    test "provisions, finds and discards each Musician's own Tunebook" do
      fiddler = @musician_repo.save(Authentication::Musician.new(username: "fiddler", credentials: "digest"))
      piper = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      assert_nil @tunebooks.find_for_owner(fiddler.id)

      created = @tunebooks.create_for_owner(fiddler.id)
      assert created.empty?
      assert_equal fiddler.id, created.owner_id
      assert_equal created.id, @tunebooks.owned_by(fiddler).id
      assert_raises(Music::ContractError) { @tunebooks.owned_by(piper) }

      @tunebooks.add_tune(created.id, Music::Tune.new(title: "The Kesh Jig"))
      @tunebooks.delete_for_owner(fiddler.id)
      assert_nil @tunebooks.find_for_owner(fiddler.id)
      assert_equal 0, Persistence::TuneRecord.count
    end

    test "refuses to delete a Musician who still owns a Tunebook" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "bodhran", credentials: "digest"))
      tunebook_id = tunebook_for(saved).id
      tunebook_repo.add_tune(tunebook_id, Music::Tune.new(title: "The Morrison's Jig"))

      assert_raises(ActiveRecord::InvalidForeignKey) { @musician_repo.delete(saved.id) }

      assert_not_nil @musician_repo.find_by_id(saved.id)
      assert_equal [ "The Morrison's Jig" ], tunebook_repo.find_by_id(tunebook_id).tunes.map(&:title)
    end

    test "records Last Practised and Confidence for a Tune in a Tunebook" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
      tune = tunebook_repo.add_tune(tunebook_for(saved).id, Music::Tune.new(title: "The Kesh Jig"))

      updated = tunebook_repo.record_practice(
        tunebook_for(saved).id,
        tune.id,
        last_practised: "2026-12-10T09:30:00Z",
        confidence: 3
      )

      assert_equal "2026-12-10T09:30:00Z", updated.last_practised
      assert_equal 3, updated.confidence

      reloaded = tunebook_repo.find_by_id(tunebook_for(saved).id).tunes.first
      assert_equal "2026-12-10T09:30:00Z", reloaded.last_practised
      assert_equal 3, reloaded.confidence
    end

    test "sorts Tunebook Tunes by last_practised, title, length, and confidence and paginates at 100 per page" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "sorter", credentials: "digest"))
      tb_id = tunebook_for(saved).id

      tunebook_repo.add_tune(tb_id, Music::Tune.new(title: "Zebra Reel", length: 64, last_practised: "2026-12-09T10:00:00Z", confidence: 3))
      tunebook_repo.add_tune(tb_id, Music::Tune.new(title: "Apple Jig", length: 32, last_practised: "2026-12-01T10:00:00Z", confidence: 1))
      tunebook_repo.add_tune(tb_id, Music::Tune.new(title: "Middle Polka", length: 16, last_practised: nil, confidence: nil))

      by_last_practised = tunebook_repo.list_tunes(tb_id, sort_by: "last_practised", direction: "asc", page: 1, per_page: 100)
      assert_equal [ "Middle Polka", "Apple Jig", "Zebra Reel" ], by_last_practised.tunes.map(&:title)

      by_last_practised_desc = tunebook_repo.list_tunes(tb_id, sort_by: "last_practised", direction: "desc", page: 1, per_page: 100)
      assert_equal [ "Zebra Reel", "Apple Jig", "Middle Polka" ], by_last_practised_desc.tunes.map(&:title)

      by_title = tunebook_repo.list_tunes(tb_id, sort_by: "title", direction: "asc", page: 1, per_page: 100)
      assert_equal [ "Apple Jig", "Middle Polka", "Zebra Reel" ], by_title.tunes.map(&:title)

      by_length_desc = tunebook_repo.list_tunes(tb_id, sort_by: "length", direction: "desc", page: 1, per_page: 100)
      assert_equal [ "Zebra Reel", "Apple Jig", "Middle Polka" ], by_length_desc.tunes.map(&:title)

      by_confidence_desc = tunebook_repo.list_tunes(tb_id, sort_by: "confidence", direction: "desc", page: 1, per_page: 100)
      assert_equal [ "Zebra Reel", "Apple Jig", "Middle Polka" ], by_confidence_desc.tunes.map(&:title)

      # Bulk insert 102 more tunes (total 105) to verify 100-per-page pagination
      now = Time.current
      rows = (1..102).map { |i| { tunebook_id: tb_id, title: format("Bulk Tune %03d", i), created_at: now, updated_at: now } }
      Persistence::TuneRecord.insert_all!(rows)

      page1 = tunebook_repo.list_tunes(tb_id, sort_by: "title", direction: "asc", page: 1, per_page: 100)
      assert_equal 105, page1.total_count
      assert_equal 2, page1.total_pages
      assert_equal 100, page1.tunes.size

      page2 = tunebook_repo.list_tunes(tb_id, sort_by: "title", direction: "asc", page: 2, per_page: 100)
      assert_equal 5, page2.tunes.size
      assert_equal 2, page2.page
    end

    test "removes a Tune only from the owning Tunebook" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      m1 = @musician_repo.save(Authentication::Musician.new(username: "owner", credentials: "digest"))
      m2 = @musician_repo.save(Authentication::Musician.new(username: "other", credentials: "digest"))
      tune = tunebook_repo.add_tune(tunebook_for(m1).id, Music::Tune.new(title: "The Kesh Jig", confidence: 2))

      refute tunebook_repo.remove_tune(tunebook_for(m2).id, tune.id)
      assert_equal [ "The Kesh Jig" ], tunebook_repo.find_by_id(tunebook_for(m1).id).tunes.map(&:title)

      assert tunebook_repo.remove_tune(tunebook_for(m1).id, tune.id)
      assert_equal [], tunebook_repo.find_by_id(tunebook_for(m1).id).tunes
    end

    test "updates a Tune's metadata and Dots while preserving Last Practised and Confidence" do
      tunebook_repo = Persistence::ActiveRecordTunebookRepository.new
      saved = @musician_repo.save(Authentication::Musician.new(username: "editor", credentials: "digest"))
      tune = tunebook_repo.add_tune(
        tunebook_for(saved).id,
        Music::Tune.new(title: "Old Title", last_practised: "2026-12-01T10:00:00Z", confidence: 2)
      )

      updated = tunebook_repo.update_tune(
        tunebook_for(saved).id,
        Music::Tune.new(
          id: tune.id,
          title: "New Title",
          key_tonic: "G",
          key_mode: "major",
          tune_type: "jig",
          beats_per_bar: 6,
          beat_unit: 8,
          length: 32,
          dots: nil
        )
      )

      assert_equal "New Title", updated.title
      assert_equal "G", updated.key_tonic
      assert_equal "2026-12-01T10:00:00Z", updated.last_practised
      assert_equal 2, updated.confidence
    end
  end
end
