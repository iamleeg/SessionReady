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
  module TuneType
    VALUES = %w[
      jig reel slip_jig hornpipe polka slide waltz
      march barndance strathspey three_two mazurka air other
    ].freeze

    LABELS = {
      "jig" => "Jig",
      "reel" => "Reel",
      "slip_jig" => "Slip Jig",
      "hornpipe" => "Hornpipe",
      "polka" => "Polka",
      "slide" => "Slide",
      "waltz" => "Waltz",
      "march" => "March",
      "barndance" => "Barndance",
      "strathspey" => "Strathspey",
      "three_two" => "3/2 Hornpipe",
      "mazurka" => "Mazurka",
      "air" => "Air",
      "other" => "Other"
    }.freeze

    DEFAULT_TIME_SIGNATURES = {
      "jig" => [ 6, 8 ],
      "reel" => [ 4, 4 ],
      "slip_jig" => [ 9, 8 ],
      "hornpipe" => [ 4, 4 ],
      "polka" => [ 4, 4 ],
      "slide" => [ 12, 8 ],
      "waltz" => [ 3, 4 ],
      "march" => [ 4, 4 ],
      "barndance" => [ 4, 4 ],
      "strathspey" => [ 4, 4 ],
      "three_two" => [ 3, 2 ],
      "mazurka" => [ 3, 4 ]
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    def self.default_time_signature(value)
      DEFAULT_TIME_SIGNATURES[value]
    end

    def self.options_for_select
      VALUES.map { |v| [ LABELS.fetch(v), v ] }
    end
  end
end
