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
  class TunebookRecord < ApplicationRecord
    self.table_name = "tunebooks"

    belongs_to :musician, class_name: "Persistence::MusicianRecord", foreign_key: :musician_id
    has_many :tunes, class_name: "Persistence::TuneRecord", foreign_key: :tunebook_id, dependent: :destroy
  end
end
