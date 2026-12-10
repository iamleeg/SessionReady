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
