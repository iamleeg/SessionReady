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
  # UC18 R4, UC19 R5: a week starts at 00:00 UTC on Sunday and ends immediately before the next one.
  # The model's ErrorLog::weekStartOf(t) and CacheLookupLog::weekStartOf(t) = t - (t - 259200).mod(604800),
  # in seconds since the epoch.
  module Week
    LENGTH = 7.days

    def self.start_of(time)
      utc = time.utc
      Time.utc(utc.year, utc.month, utc.day) - utc.wday.days
    end

    # The start of every week from the week of the earliest of week_starts to the week of now, oldest
    # first; just the current week when there are none (UC18 R5, UC19 R6).
    #   pre: week_starts->forAll(w | w <= weekStartOf(now))
    def self.through(now, week_starts)
      current = start_of(now)
      raise ContractError, "Precondition violated: no week starts after the current week" if week_starts.any? { |w| w > current }

      week = week_starts.min || current
      weeks = []
      while week <= current
        weeks << week
        week += LENGTH
      end
      weeks
    end
  end
end
