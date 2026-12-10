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

class CreateAuthenticationAndTunebookTables < ActiveRecord::Migration[8.1]
  def change
    create_table :musicians do |t|
      t.string :username, null: false
      t.string :credential_digest, null: false
      t.timestamps
    end
    add_index :musicians, :username, unique: true

    create_table :tunebooks do |t|
      t.references :musician, null: false, foreign_key: true, index: { unique: true }
      t.timestamps
    end

    create_table :contexts do |t|
      t.references :musician, null: false, foreign_key: true
      t.timestamps
    end
  end
end
