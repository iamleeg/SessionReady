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

# UC18: weekly Error counts for each origin (kept forever) and recent Error Reports (pruned weekly).
class CreateErrorLog < ActiveRecord::Migration[8.1]
  def change
    create_table :error_tallies do |t|
      t.string :origin, null: false
      t.datetime :week_start, null: false
      t.integer :count, null: false, default: 0
      t.datetime :last_occurred_at, null: false
    end
    add_index :error_tallies, %i[origin week_start], unique: true

    create_table :error_reports do |t|
      t.string :origin, null: false
      t.string :step_use_case
      t.integer :step_number
      t.datetime :occurred_at, null: false
      t.string :summary, null: false
      t.text :description, null: false, default: ""
      t.text :technical_detail, null: false, default: ""
      t.timestamps
    end
    add_index :error_reports, %i[origin occurred_at]
    add_index :error_reports, :occurred_at
  end
end
