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

require "json"

module TheSession
  # Incrementally parses a top-level JSON array of objects (`[{...}, ...]`) fed
  # in arbitrary byte chunks, yielding each parsed Hash as soon as its closing
  # brace is seen so large dumps can be processed with bounded memory.
  class JsonArrayStreamParser
    class GitLfsPointerError < StandardError; end

    LFS_POINTER_PREFIX = "version https://git-lfs.github.com/spec/".b
    MAX_ELEMENT_BYTES = 1_048_576
    NON_WHITESPACE_RE = /[^ \t\r\n]/n
    STRING_SCAN_RE = /["\\]/n
    OBJECT_SCAN_RE = /[{}"]/n
    NON_ARRAY_JSON_START_BYTES = [
      "{".getbyte(0),
      '"'.getbyte(0),
      "-".getbyte(0),
      *("0".getbyte(0).."9".getbyte(0))
    ].freeze

    def initialize(&on_element)
      @on_element = on_element
      @state = :before_array
      @leading_bytes = String.new(encoding: Encoding::BINARY)
      @element_buffer = String.new(encoding: Encoding::BINARY)
      @depth = 0
      @in_string = false
      @escaped = false
    end

    def <<(chunk)
      return if chunk.nil? || chunk.empty?

      data = chunk.b
      pos = 0
      len = data.bytesize

      while pos < len
        case @state
        when :before_array
          pos = skip_whitespace(data, pos)
          break if pos >= len

          byte = data.getbyte(pos)
          if byte == 91 # '['
            @state = :expect_element_or_end
            pos += 1
          elsif byte == 118 # 'v' (potential Git LFS pointer)
            @leading_bytes.clear
            @state = :checking_lfs_pointer
          elsif NON_ARRAY_JSON_START_BYTES.include?(byte)
            raise ArgumentError, "Expected JSON array from TheSession-data dump"
          elsif byte == 116 || byte == 102 || byte == 110 # 't', 'f', 'n' (true/false/null)
            @leading_bytes.clear
            @state = :checking_literal_non_array
          else
            raise JSON::ParserError, "Unexpected byte at start of JSON stream"
          end

        when :checking_lfs_pointer
          needed = LFS_POINTER_PREFIX.bytesize - @leading_bytes.bytesize
          take = [ needed, len - pos ].min
          @leading_bytes << data.byteslice(pos, take)
          pos += take

          if @leading_bytes.start_with?(LFS_POINTER_PREFIX)
            raise GitLfsPointerError, "Received a Git LFS pointer instead of TheSession-data JSON dump"
          elsif !LFS_POINTER_PREFIX.start_with?(@leading_bytes)
            raise JSON::ParserError, "Unexpected token at start of JSON stream"
          end

        when :checking_literal_non_array
          needed = 6 - @leading_bytes.bytesize
          take = [ needed, len - pos ].min
          @leading_bytes << data.byteslice(pos, take)
          pos += take

          check_literal_non_array(eof: false) if @leading_bytes.bytesize >= 6

        when :expect_element_or_end
          pos = skip_whitespace(data, pos)
          break if pos >= len

          byte = data.getbyte(pos)
          if byte == 93 # ']'
            @state = :after_array
            pos += 1
          elsif byte == 123 # '{'
            start_element
            pos += 1
          else
            raise JSON::ParserError, "Expected JSON object or ']' in array"
          end

        when :expect_comma_or_end
          pos = skip_whitespace(data, pos)
          break if pos >= len

          byte = data.getbyte(pos)
          if byte == 44 # ','
            @state = :expect_element
            pos += 1
          elsif byte == 93 # ']'
            @state = :after_array
            pos += 1
          else
            raise JSON::ParserError, "Expected ',' or ']' after JSON object"
          end

        when :expect_element
          pos = skip_whitespace(data, pos)
          break if pos >= len

          if data.getbyte(pos) == 123 # '{'
            start_element
            pos += 1
          else
            raise JSON::ParserError, "Expected JSON object after ','"
          end

        when :in_element
          pos = scan_element(data, pos, len)

        when :after_array
          pos = skip_whitespace(data, pos)
          break if pos >= len

          raise JSON::ParserError, "Unexpected trailing content after JSON array"
        end
      end

      self
    end

    def finish
      case @state
      when :after_array
        nil
      when :checking_literal_non_array
        check_literal_non_array(eof: true)
      when :checking_lfs_pointer
        raise JSON::ParserError, "Unexpected token at start of JSON stream"
      else
        raise JSON::ParserError, "Unexpected end of JSON input"
      end
    end

    private

    def skip_whitespace(data, pos)
      data.index(NON_WHITESPACE_RE, pos) || data.bytesize
    end

    def start_element
      @element_buffer.clear
      @element_buffer.force_encoding(Encoding::BINARY)
      @element_buffer << "{"
      @depth = 1
      @in_string = false
      @escaped = false
      @state = :in_element
    end

    def scan_element(data, pos, len)
      elem_start = pos
      completed = false

      while pos < len
        if @in_string
          if @escaped
            @escaped = false
            pos += 1
            next
          end

          idx = data.index(STRING_SCAN_RE, pos)
          unless idx
            pos = len
            break
          end

          if data.getbyte(idx) == 92 # '\\'
            if idx + 1 < len
              pos = idx + 2
            else
              @escaped = true
              pos = len
            end
          else # '"'
            @in_string = false
            pos = idx + 1
          end
        else
          idx = data.index(OBJECT_SCAN_RE, pos)
          unless idx
            pos = len
            break
          end

          byte = data.getbyte(idx)
          if byte == 34 # '"'
            @in_string = true
            pos = idx + 1
          elsif byte == 123 # '{'
            @depth += 1
            pos = idx + 1
          else # '}'
            @depth -= 1
            pos = idx + 1
            if @depth == 0
              completed = true
              break
            end
          end
        end
      end

      append_element_bytes(data, elem_start, pos - elem_start) if pos > elem_start

      if completed
        emit_element
        @state = :expect_comma_or_end
      end

      pos
    end

    def append_element_bytes(data, start_pos, length)
      if @element_buffer.bytesize + length > MAX_ELEMENT_BYTES
        raise JSON::ParserError, "JSON object element exceeds maximum size of #{MAX_ELEMENT_BYTES} bytes"
      end

      @element_buffer << data.byteslice(start_pos, length)
    end

    def emit_element
      @element_buffer.force_encoding(Encoding::UTF_8)
      raise JSON::ParserError, "Invalid UTF-8 in JSON stream" unless @element_buffer.valid_encoding?

      parsed = JSON.parse(@element_buffer)
      @element_buffer.clear
      @element_buffer.force_encoding(Encoding::BINARY)
      @on_element&.call(parsed)
    end

    def check_literal_non_array(eof:)
      if /\A(?:true|false|null)(?:[ \t\r\n]|\z)/n.match?(@leading_bytes) && (eof || @leading_bytes.bytesize >= 5)
        raise ArgumentError, "Expected JSON array from TheSession-data dump"
      end

      raise JSON::ParserError, "Unexpected token at start of JSON stream"
    end
  end
end
