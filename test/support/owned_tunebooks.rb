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

# Ownership for in-memory Music::Ports::TunebookRepository fakes: Music::Tunebook.owner is the Musician,
# and a Musician does not know their Tunebook. Include in a fake, then `own(musician, tunebook)`.
module OwnedTunebooks
  # Records the Tunebook as the Musician's, and returns it with its owner set.
  def own(musician, tunebook = Music::Tunebook.new)
    owned = Music::Tunebook.new(id: tunebook.id || owned_tunebooks.size + 1, owner_id: musician.id, tunes: tunebook.tunes)
    owned_tunebooks[musician.id] = owned
  end

  def find_for_owner(musician_id)
    owned_tunebooks[musician_id]
  end

  def create_for_owner(musician_id)
    owned_tunebooks[musician_id] = Music::Tunebook.new(id: owned_tunebooks.size + 1, owner_id: musician_id)
  end

  def delete_for_owner(musician_id)
    owned_tunebooks.delete(musician_id)
  end

  def owned_tunebooks
    @owned_tunebooks ||= {}
  end
end

# A Tunebook repository that only knows who owns which Tunebook.
class OwnedTunebookRepository < Music::Ports::TunebookRepository
  include OwnedTunebooks
end
