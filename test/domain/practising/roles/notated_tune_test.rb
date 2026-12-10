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

require "test_helper"

module Practising
  module Roles
    class NotatedTuneTest < ActiveSupport::TestCase
      test "extracts the first four bars for preview scope" do
        tune = Music::Tune.new(
          id: 1,
          title: "The Kesh Jig",
          key_tonic: "G",
          key_mode: "major",
          beats_per_bar: 6,
          beat_unit: 8,
          dots: "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
        )
        role = NotatedTune.new(tune)

        preview = role.disclose_dots(scope: DisclosureScope::PREVIEW)

        assert_equal "G3 GAB|ABA ABd|edd gdd|edB dBA|", preview
      end

      test "preserves ABC headers and leading repeat barlines in four-bar preview" do
        abc = <<~ABC
          X:1
          T:The Kesh Jig
          M:6/8
          K:Gmaj
          |:G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|
        ABC
        tune = Music::Tune.new(id: 1, title: "The Kesh Jig", dots: abc)
        role = NotatedTune.new(tune)

        preview = role.disclose_dots(scope: DisclosureScope::PREVIEW)

        assert_includes preview, "K:Gmaj"
        assert_includes preview, "|:G3 GAB|ABA ABd|edd gdd|edB dBA|"
        assert_not_includes preview, "edB dBA|G3 GAB|"
      end

      test "returns the full stored Dots for full scope" do
        dots = "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
        tune = Music::Tune.new(id: 1, title: "The Kesh Jig", dots: dots)
        role = NotatedTune.new(tune)

        assert_equal dots, role.disclose_dots(scope: DisclosureScope::FULL)
      end

      test "synthesizes M: and K: headers in renderable_abc when body-only Dots are stored" do
        tune = Music::Tune.new(
          id: 1,
          title: "The Kesh Jig",
          key_tonic: "G",
          key_mode: "major",
          beats_per_bar: 6,
          beat_unit: 8,
          dots: "G3 GAB|ABA ABd|"
        )
        role = NotatedTune.new(tune)

        renderable = role.renderable_abc("G3 GAB|ABA ABd|")

        assert_includes renderable, "M:6/8"
        assert_includes renderable, "K:Gmaj"
        assert_includes renderable, "G3 GAB|ABA ABd|"
      end

      test "renderable_abc converts standalone ! line breaks to newlines, preserves !trill!, and inserts missing M:" do
        abc = <<~ABC
          X: 1
          T: The South Wind
          R: waltz
          K: Gmajor
          dc|B3A G2|B3c d2|! B3A G2|!trill!E3D E2||
        ABC
        tune = Music::Tune.new(
          id: 1,
          title: "The South Wind",
          key_tonic: "G",
          key_mode: "major",
          tune_type: "waltz",
          beats_per_bar: 3,
          beat_unit: 4,
          dots: abc
        )
        renderable = NotatedTune.new(tune).renderable_abc(abc)

        assert_includes renderable, "M:3/4\nK: Gmajor"
        assert_includes renderable, "B3c d2|\nB3A G2|"
        assert_includes renderable, "!trill!E3D E2||"
        assert_not_includes renderable, "|! "
      end

      test "enforces OCL preconditions on non-empty Dots and valid DisclosureScope" do
        no_dots = Music::Tune.new(id: 1, title: "Mystery Reel", dots: nil)
        assert_raises(Practising::ContractError) do
          NotatedTune.new(no_dots).disclose_dots(scope: DisclosureScope::PREVIEW)
        end

        with_dots = Music::Tune.new(id: 2, title: "The Kesh Jig", dots: "G3 GAB|")
        assert_raises(Practising::ContractError) do
          NotatedTune.new(with_dots).disclose_dots(scope: "invalid")
        end
      end
    end
  end
end
