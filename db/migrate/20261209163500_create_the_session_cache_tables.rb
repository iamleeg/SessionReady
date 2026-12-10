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

class CreateTheSessionCacheTables < ActiveRecord::Migration[8.1]
  def change
    create_table :the_session_tunes do |t|
      t.integer :tune_id, null: false
      t.string :name, null: false
      t.string :tune_type
      t.timestamps
    end
    add_index :the_session_tunes, :tune_id, unique: true

    create_table :the_session_settings do |t|
      t.integer :setting_id, null: false
      t.integer :tune_id, null: false
      t.string :key
      t.string :meter
      t.text :abc, null: false
      t.timestamps
    end
    add_index :the_session_settings, :setting_id, unique: true
    add_index :the_session_settings, :tune_id
  end
end
