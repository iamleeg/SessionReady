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

module Persistence
  class MusicianRecord < ApplicationRecord
    self.table_name = "musicians"

    # No Tunebook here: a Tunebook names its owner, and Music::TunebookHoldings discards it (UC12). The
    # foreign key refuses to delete a Musician who still owns one.
    has_many :sign_ins, class_name: "Persistence::SignInRecord", foreign_key: :musician_id, dependent: :destroy
  end
end
