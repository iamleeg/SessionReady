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
  module Mode
    VALUES = %w[major minor dorian mixolydian lydian phrygian locrian].freeze

    LABELS = {
      "major" => "Major",
      "minor" => "Minor",
      "dorian" => "Dorian",
      "mixolydian" => "Mixolydian",
      "lydian" => "Lydian",
      "phrygian" => "Phrygian",
      "locrian" => "Locrian"
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    def self.options_for_select
      VALUES.map { |v| [ LABELS.fetch(v), v ] }
    end
  end
end
