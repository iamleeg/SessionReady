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
require "tempfile"

module Abc
  class SubprocessAbcParserTest < ActiveSupport::TestCase
    test "parses valid ABC in an isolated child process" do
      parser = Abc::SubprocessAbcParser.new
      abc = File.read(Rails.root.join("test/fixtures/abc_corpus/cooleys.abc"))

      result = parser.parse(abc)
      assert result.success?
      assert_equal "Cooley's", result.attributes[:title]
      assert_equal "E", result.attributes[:key_tonic]
      assert_equal "dorian", result.attributes[:key_mode]
      assert_equal 32, result.attributes[:length]
    end

    test "returns clean failure for malformed ABC via subprocess" do
      parser = Abc::SubprocessAbcParser.new
      result = parser.parse("not valid abc at all")

      assert_not result.success?
      assert_equal :missing_title, result.error_code
    end

    test "rejects oversized input before spawning a subprocess" do
      parser = Abc::SubprocessAbcParser.new(max_input_bytes: 32)
      result = parser.parse("T:Too Long\nK:G\n" + ("ABCD|" * 20))

      assert_not result.success?
      assert_equal :input_too_large, result.error_code
    end

    test "kills a hanging parser subprocess on timeout and returns parse_timeout" do
      Tempfile.create([ "slow_parser", ".rb" ]) do |f|
        f.write("sleep 10\n")
        f.flush

        parser = Abc::SubprocessAbcParser.new(executable: f.path, timeout_seconds: 0.15)
        result = parser.parse("T:Test\nK:G\n|ABCD|")

        assert_not result.success?
        assert_equal :parse_timeout, result.error_code
      end
    end

    test "handles a crashing parser subprocess cleanly without raising" do
      Tempfile.create([ "crashing_parser", ".rb" ]) do |f|
        f.write("exit 1\n")
        f.flush

        parser = Abc::SubprocessAbcParser.new(executable: f.path)
        result = parser.parse("T:Test\nK:G\n|ABCD|")

        assert_not result.success?
        assert_equal :parse_error, result.error_code
      end
    end
  end
end
