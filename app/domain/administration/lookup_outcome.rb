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
  # Whether a lookup of a Tune from thesession.org found it in the local cache (UC19 R2). Mirrors the
  # LookupOutcome enumeration in the model.
  module LookupOutcome
    HIT = "hit"
    MISS = "miss"
    VALUES = [ HIT, MISS ].freeze

    def self.valid?(value) = VALUES.include?(value)
  end
end
