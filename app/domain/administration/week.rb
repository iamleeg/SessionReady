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

module Administration
  # UC18 R4: a week starts at 00:00 UTC on Sunday and ends immediately before the next one.
  # The model's ErrorLog::weekStartOf(t) = t - (t - 259200).mod(604800), in seconds since the epoch.
  module Week
    LENGTH = 7.days

    def self.start_of(time)
      utc = time.utc
      Time.utc(utc.year, utc.month, utc.day) - utc.wday.days
    end
  end
end
