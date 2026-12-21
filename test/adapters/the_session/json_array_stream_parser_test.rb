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

module TheSession
  class JsonArrayStreamParserTest < ActiveSupport::TestCase
    test "parses objects streamed one byte at a time including escapes, nested structures, and split UTF-8" do
      payload = [
        {
          "tune_id" => "1",
          "name" => "Séamus's \"Reel\" \\ Path",
          "abc" => "|:EBBA {g}B2 EB:|",
          "meta" => { "nested" => [ 1, 2 ] }
        },
        {
          "tune_id" => "2",
          "name" => "An tSeánbhean Bhocht",
          "abc" => "|:G2 GD\\nEDEG:|"
        }
      ].to_json

      parsed = []
      parser = TheSession::JsonArrayStreamParser.new { |row| parsed << row }
      payload.b.each_byte { |b| parser << b.chr }
      parser.finish

      assert_equal 2, parsed.size
      assert_equal "Séamus's \"Reel\" \\ Path", parsed[0]["name"]
      assert_equal({ "nested" => [ 1, 2 ] }, parsed[0]["meta"])
      assert_equal "An tSeánbhean Bhocht", parsed[1]["name"]
    end

    test "handles an empty JSON array" do
      parsed = []
      parser = TheSession::JsonArrayStreamParser.new { |row| parsed << row }
      parser << "  [ \n ]  "
      parser.finish

      assert_empty parsed
    end

    test "raises GitLfsPointerError when fed a Git LFS pointer split across chunks" do
      pointer = "version https://git-lfs.github.com/spec/v1\noid sha256:abc123\nsize 98765432\n"
      parser = TheSession::JsonArrayStreamParser.new

      assert_raises(TheSession::JsonArrayStreamParser::GitLfsPointerError) do
        pointer.b.scan(/.{1,7}/m).each { |chunk| parser << chunk }
        parser.finish
      end
    end

    test "raises ArgumentError when top-level JSON value is not an array" do
      [ '{"error":"oops"}', '"string"', "123", "true", "false", "null" ].each do |non_array|
        parser = TheSession::JsonArrayStreamParser.new
        assert_raises(ArgumentError, "Expected ArgumentError for #{non_array}") do
          parser << non_array
          parser.finish
        end
      end
    end

    test "raises JSON::ParserError on truncated or malformed JSON" do
      [ '[{"a":1}', '[{"a":1},]', '[{"a":1}] trailing', "<html>error</html>", "[123]" ].each do |bad_json|
        parser = TheSession::JsonArrayStreamParser.new
        assert_raises(JSON::ParserError, "Expected JSON::ParserError for #{bad_json}") do
          parser << bad_json
          parser.finish
        end
      end
    end
  end
end
