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
require_relative "../../../lib/abc_parser/parser"

module AbcParser
  class ParserTest < ActiveSupport::TestCase
    test "parses Cooley's reel with repeated sections counting twice to 32 bars" do
      abc = File.read(Rails.root.join("test/fixtures/abc_corpus/cooleys.abc"))
      result = AbcParser::Parser.parse(abc)

      assert result[:ok], "Expected valid parse: #{result.inspect}"
      attrs = result[:attributes]
      assert_equal "Cooley's", attrs[:title]
      assert_equal "E", attrs[:key_tonic]
      assert_equal "dorian", attrs[:key_mode]
      assert_equal "reel", attrs[:tune_type]
      assert_equal 4, attrs[:beats_per_bar]
      assert_equal 4, attrs[:beat_unit]
      assert_equal 32, attrs[:length]
      assert_includes attrs[:dots], "T:Cooley's"
    end

    test "parses The Kesh Jig (32 bars) and The Butterfly slip jig (24 bars)" do
      kesh = AbcParser::Parser.parse(File.read(Rails.root.join("test/fixtures/abc_corpus/kesh_jig.abc")))
      assert kesh[:ok]
      assert_equal "The Kesh Jig", kesh[:attributes][:title]
      assert_equal "G", kesh[:attributes][:key_tonic]
      assert_equal "major", kesh[:attributes][:key_mode]
      assert_equal "jig", kesh[:attributes][:tune_type]
      assert_equal 6, kesh[:attributes][:beats_per_bar]
      assert_equal 8, kesh[:attributes][:beat_unit]
      assert_equal 32, kesh[:attributes][:length]

      butterfly = AbcParser::Parser.parse(File.read(Rails.root.join("test/fixtures/abc_corpus/butterfly.abc")))
      assert butterfly[:ok]
      assert_equal "The Butterfly", butterfly[:attributes][:title]
      assert_equal "E", butterfly[:attributes][:key_tonic]
      assert_equal "minor", butterfly[:attributes][:key_mode]
      assert_equal "slip_jig", butterfly[:attributes][:tune_type]
      assert_equal 9, butterfly[:attributes][:beats_per_bar]
      assert_equal 8, butterfly[:attributes][:beat_unit]
      assert_equal 24, butterfly[:attributes][:length]
    end

    test "counts first and second time endings (|1 ... :|2 ... ||) once each as in Indian Point (32 bars)" do
      abc = File.read(Rails.root.join("test/fixtures/abc_corpus/indian_point.abc"))
      result = AbcParser::Parser.parse(abc)

      assert result[:ok], "Expected valid parse: #{result.inspect}"
      attrs = result[:attributes]
      assert_equal "Indian Point", attrs[:title]
      assert_equal "E", attrs[:key_tonic]
      assert_equal "minor", attrs[:key_mode]
      assert_equal "jig", attrs[:tune_type]
      assert_equal 6, attrs[:beats_per_bar]
      assert_equal 8, attrs[:beat_unit]
      assert_equal 32, attrs[:length]
    end

    test "treats standalone ! as line breaks (not decorations) and drops pickup before |:" do
      angeline = <<~ABC
        X: 1
        T: Angeline The Baker
        R: polka
        K: Dmajor
        |:d/B/|AB d>A|B d2 d/B/|AB d/B/A|! B3 d/B/|AB d>e|fe d>e|fe dB|A>B A:|! |:f/g/|af ed/e/|fe df/g/|af ed|B>B Bf/g/|! af ed/e/|fe dd/e/|fe dB|A>B A:|
      ABC
      res1 = AbcParser::Parser.parse(angeline)
      assert res1[:ok]
      assert_equal 32, res1[:attributes][:length]

      lanoe = <<~ABC
        X: 1
        T: Captain Lanoe's Quick March
        R: jig
        K: Gmajor
        |:G2B d2d|gfe d3|cdc BcB|AGA B2G|! G2B d2d|gfe d3|cdc BcB|AGA G3:|! |:B3 B3|BAB c3|B2c d2c|B2A B2G|! B3 B3|BAB c3|B2g dBG|A3 G3:|
      ABC
      res2 = AbcParser::Parser.parse(lanoe)
      assert res2[:ok]
      assert_equal 32, res2[:attributes][:length]

      pickup_before_repeat = <<~ABC
        X: 1
        T: Pickup Reel
        R: reel
        K: Dmajor
        FG|:AB AF A2 de|fg fe d3 A|Bc dB AB AF|G2 E2 E2 FG|! AB AF A2 de|fg fe d3 A|Bc dB AB AF|G2 E2 E4:|
      ABC
      res3 = AbcParser::Parser.parse(pickup_before_repeat)
      assert res3[:ok]
      assert_equal 16, res3[:attributes][:length]

      three_two_pickup = <<~ABC
        X: 1
        T: The Old Lancashire Hornpipe
        R: three-two
        K: Dmajor
        B2A2G2|:F3 ED2 f2e2d2|e2E4 B2A2G2|F3 ED2 f2e2dc|! d6 B2A2G2:|F2A2G2 B2A2B2|=c2E4 B2A2G2|F2A2G2 B2A2B^c|! d6 B2A2G2|F2A2G2 B2A2d2|e2E4 B2A2G2|F2A2G2 B2A2Bc|! d6 f2g2a2|:f3 ed2 f2e2d2|c2e4 f2g2a2|f3 ed2 f2e2dc|1 d6 f2g2a2:|2 d6 B2A2G2||
      ABC
      res4 = AbcParser::Parser.parse(three_two_pickup)
      assert res4[:ok]
      assert_equal 24, res4[:attributes][:length]
    end

    test "supports C, C|, sharps, flats, modes, and default meter from R:" do
      abc = <<~ABC
        X:1
        T:Cut Time Tune
        M:C|
        K:F#m
        |ABCD|EFGA|BCDE|FGAB|
      ABC
      res = AbcParser::Parser.parse(abc)
      assert res[:ok]
      assert_equal "FSharp", res[:attributes][:key_tonic]
      assert_equal "minor", res[:attributes][:key_mode]
      assert_equal 2, res[:attributes][:beats_per_bar]
      assert_equal 2, res[:attributes][:beat_unit]
      assert_equal 4, res[:attributes][:length]

      derived_meter = AbcParser::Parser.parse("T:No Meter Jig\nR:jig\nK:Dmix\n|:AAA BBB|CCC DDD:|\n")
      assert derived_meter[:ok]
      assert_equal "D", derived_meter[:attributes][:key_tonic]
      assert_equal "mixolydian", derived_meter[:attributes][:key_mode]
      assert_equal 6, derived_meter[:attributes][:beats_per_bar]
      assert_equal 8, derived_meter[:attributes][:beat_unit]
      assert_equal 4, derived_meter[:attributes][:length]
    end

    test "cleanly rejects malformed, empty, oversized, or NUL-containing ABC" do
      assert_equal "empty_input", AbcParser::Parser.parse("")[:error_code]
      assert_equal "input_too_large", AbcParser::Parser.parse("A" * (AbcParser::MAX_INPUT_BYTES + 1))[:error_code]
      assert_equal "invalid_encoding", AbcParser::Parser.parse("T:Hi\0\nK:G\n|ABCD|")[:error_code]
      assert_equal "missing_title", AbcParser::Parser.parse("X:1\nK:G\n|ABCD|")[:error_code]
      assert_equal "missing_key", AbcParser::Parser.parse("X:1\nT:No Key\n|ABCD|")[:error_code]
      assert_equal "invalid_key", AbcParser::Parser.parse("T:Bad Key\nK:Hblues\n|ABCD|")[:error_code]
      assert_equal "invalid_meter", AbcParser::Parser.parse("T:Bad Meter\nM:0/4\nK:G\n|ABCD|")[:error_code]
      assert_equal "missing_body", AbcParser::Parser.parse("T:No Body\nK:G\n")[:error_code]
    end
  end
end
