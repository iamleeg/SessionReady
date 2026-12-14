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
  module Ports
    class TunebookRepository
      Page = Data.define(:tunes, :total_count, :page, :per_page, :total_pages)

      def find_by_id(id)
        raise NotImplementedError
      end

      # The Tunebook owned by the Musician: Music::Tunebook.allInstances()->any(t | t.owner = musician).
      # nil when they own none.
      def find_for_owner(musician_id)
        raise NotImplementedError
      end

      # The Tunebook every signed-in Musician owns (Music::TunebookHoldings provisions it at UC01):
      #   Music::Tunebook.allInstances()->one(t | t.owner = musician)
      def owned_by(musician)
        tunebook = find_for_owner(musician.id)
        return tunebook if tunebook

        raise ContractError, "Invariant violated: Music::Tunebook.allInstances()->one(t | t.owner = musician)"
      end

      # A new, empty Tunebook owned by the Musician (UC01).
      def create_for_owner(musician_id)
        raise NotImplementedError
      end

      # Discards the Musician's Tunebook and its Tunes, if they own one (UC12).
      def delete_for_owner(musician_id)
        raise NotImplementedError
      end

      def add_tune(tunebook_id, tune)
        raise NotImplementedError
      end

      def record_practice(tunebook_id, tune_id, last_practised:, confidence:)
        raise NotImplementedError
      end

      def list_tunes(tunebook_id, sort_by:, direction:, page:, per_page:)
        raise NotImplementedError
      end

      def remove_tune(tunebook_id, tune_id)
        raise NotImplementedError
      end

      def update_tune(tunebook_id, tune)
        raise NotImplementedError
      end
    end
  end
end
