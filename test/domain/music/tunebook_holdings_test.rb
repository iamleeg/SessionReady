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
require "support/owned_tunebooks"

module Music
  class TunebookHoldingsTest < ActiveSupport::TestCase
    setup do
      @tunebooks = OwnedTunebookRepository.new
      @holdings = TunebookHoldings.new(tunebook_repository: @tunebooks)
      @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "digest")
    end

    test "provisions one empty Tunebook, and releases it" do
      assert @holdings.provision_for(@musician).empty?

      @holdings.release_for(@musician)
      assert_nil @tunebooks.find_for_owner(1)
    end

    test "refuses to provision a Musician who already owns a Tunebook, and leaves it alone" do
      @tunebooks.own(@musician, Tunebook.new(tunes: [ Tune.new(title: "The Kesh Jig") ]))

      error = assert_raises(ContractError) { @holdings.provision_for(@musician) }

      assert_match(/Precondition violated/, error.message)
      assert_equal [ "The Kesh Jig" ], @tunebooks.find_for_owner(1).tunes.map(&:title)
    end
  end
end
