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

module Authentication
  class MusicianTest < ActiveSupport::TestCase
    test "constructs a valid Musician with an empty Tunebook by default" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret")

      assert_equal "fiddler", musician.username
      assert_equal "hashed-secret", musician.credentials
      assert_instance_of Music::Tunebook, musician.tunebook
      assert musician.tunebook.empty?
    end

    test "enforces OCL invariant username.size() > 0" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "", credentials: "hashed-secret")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "   ", credentials: "hashed-secret")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: nil, credentials: "hashed-secret")
      end
    end

    test "enforces OCL invariant credentials.size() > 0" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: "")
      end

      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: nil)
      end
    end

    test "enforces structural 1..1 association with Music::Tunebook" do
      assert_raises(Authentication::ContractError) do
        Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret", tunebook: nil)
      end
    end

    test "has Shortcuts enabled by default" do
      assert Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret").shortcuts_enabled?
    end

    test "enforces that shortcutsEnabled is a Boolean" do
      [ nil, "false", 1 ].each do |value|
        assert_raises(Authentication::ContractError) do
          Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret", shortcuts_enabled: value)
        end
      end
    end

    test "keeps its shortcut preference when its credentials change" do
      musician = Authentication::Musician.new(username: "fiddler", credentials: "old", shortcuts_enabled: false)

      assert_not musician.with_credentials("new").shortcuts_enabled?
    end

    test "is not an Administrator by default" do
      assert_not Authentication::Musician.new(username: "fiddler", credentials: "hashed-secret").administrator?
    end

    test "can be an Administrator" do
      assert Authentication::Musician.new(username: "admin", credentials: "hashed-secret", administrator: true).administrator?
    end

    test "enforces that isAdministrator is a Boolean" do
      [ nil, "true", 1 ].each do |value|
        assert_raises(Authentication::ContractError) do
          Authentication::Musician.new(username: "admin", credentials: "hashed-secret", administrator: value)
        end
      end
    end

    test "stays an Administrator when its credentials change" do
      musician = Authentication::Musician.new(username: "admin", credentials: "old", administrator: true)

      assert musician.with_credentials("new").administrator?
    end
  end
end
