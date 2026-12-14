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

module Music
  class TheSessionSettingFormatterTest < ActiveSupport::TestCase
    test "builds a complete ABC document with headers from TuneEntry and SettingEntry" do
      entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
        tune_id: 1,
        name: "Cooley's",
        tune_type: "reel",
        settings: []
      )
      setting = Music::Ports::TheSessionCatalog::SettingEntry.new(
        setting_id: 11,
        key: "Edor",
        meter: "4/4",
        abc: "|:EBBA B2 EB|B2 AB dBAG:|"
      )

      doc = TheSessionSettingFormatter.build_abc_document(entry, setting)

      assert_equal "X:1\nT:Cooley's\nR:reel\nM:4/4\nK:Edor\n|:EBBA B2 EB|B2 AB dBAG:|", doc
    end

    test "omits optional R:, M:, and K: headers when absent or empty" do
      entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
        tune_id: 2,
        name: "Untitled",
        tune_type: "",
        settings: []
      )
      setting = Music::Ports::TheSessionCatalog::SettingEntry.new(
        setting_id: 21,
        key: nil,
        meter: "",
        abc: "|ABCD|"
      )

      doc = TheSessionSettingFormatter.build_abc_document(entry, setting)

      assert_equal "X:1\nT:Untitled\n|ABCD|", doc
    end

    test "converts ABC 1.6 standalone '!' line breaks to newlines while preserving ABC 2.1 decorations" do
      raw = "|:G2 GD !trill!EDEG|! AGAB !fermata!d2 Bd|!"
      normalized = TheSessionSettingFormatter.normalize_line_breaks(raw)

      assert_equal "|:G2 GD !trill!EDEG|\nAGAB !fermata!d2 Bd|\n", normalized
    end
  end
end
