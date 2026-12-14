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

module Music
  class Tunebook
    # owner_id: the Authentication::Musician who owns this Tunebook (Tunebook.owner). Music depends on
    # Authentication, never the reverse, so a Musician does not know their Tunebook.
    attr_reader :id, :owner_id

    def initialize(tunes: [], id: nil, owner_id: nil)
      raise ContractError, "tunes must be an Array" unless tunes.is_a?(Array)

      @id = id
      @owner_id = owner_id
      @tunes = tunes.dup.freeze
      check_invariants!
    end

    def tunes
      @tunes
    end

    def empty?
      @tunes.empty?
    end

    def includes_title?(title)
      @tunes.any? { |t| t.title == title }
    end

    private

    # OCL invariant from SessionReady model (Music::Tunebook):
    # - inv: self.tunes->isUnique(t | t.title)
    def check_invariants!
      titles = @tunes.map(&:title)
      if titles.uniq.size != titles.size
        raise ContractError, "Invariant violated: Tunebook.tunes->isUnique(t | t.title)"
      end
    end
  end
end
