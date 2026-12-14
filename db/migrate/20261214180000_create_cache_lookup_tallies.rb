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

# UC19: weekly counts of Cache Hits and Cache Misses for lookups of Tunes from thesession.org.
class CreateCacheLookupTallies < ActiveRecord::Migration[8.1]
  def change
    create_table :cache_lookup_tallies do |t|
      t.datetime :week_start, null: false
      t.integer :hits, null: false, default: 0
      t.integer :misses, null: false, default: 0
    end
    add_index :cache_lookup_tallies, :week_start, unique: true
  end
end
