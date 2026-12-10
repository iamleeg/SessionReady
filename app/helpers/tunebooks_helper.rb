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

module TunebooksHelper
  def tunebook_sort_link(label, field, current_sort:, current_direction:)
    is_active = current_sort == field
    next_direction = is_active && current_direction == "asc" ? "desc" : "asc"
    indicator =
      if is_active
        current_direction == "asc" ? " ▲" : " ▼"
      else
        ""
      end

    link_to "#{label}#{indicator}",
            tunebook_path(sort: field, direction: next_direction, page: 1)
  end

  def tunebook_aria_sort(field, current_sort:, current_direction:)
    return "none" unless current_sort == field

    current_direction == "asc" ? "ascending" : "descending"
  end
end
