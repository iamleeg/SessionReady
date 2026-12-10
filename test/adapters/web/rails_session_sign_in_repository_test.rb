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
