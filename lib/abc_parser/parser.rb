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

# Standalone, zero-Rails, linear-time ABC 2.1 parser.
# Safe to run inside an isolated subprocess and to fuzz directly at high throughput.
module AbcParser
  MAX_INPUT_BYTES = 65_536

  TONIC_MAP = {
    "A" => "A",
    "A#" => "Bb", "Bb" => "Bb",
    "B" => "B", "Cb" => "B",
    "B#" => "C", "C" => "C",
    "C#" => "CSharp", "Db" => "CSharp",
    "D" => "D",
    "D#" => "Eb", "Eb" => "Eb",
    "E" => "E", "Fb" => "E",
    "E#" => "F", "F" => "F",
    "F#" => "FSharp", "Gb" => "FSharp",
    "G" => "G",
    "G#" => "Ab", "Ab" => "Ab"
  }.freeze

  MODE_MAP = {
    "" => "major", "maj" => "major", "major" => "major", "ion" => "major", "ionian" => "major",
    "m" => "minor", "min" => "minor", "minor" => "minor", "aeo" => "minor", "aeolian" => "minor",
    "dor" => "dorian", "dorian" => "dorian",
    "mix" => "mixolydian", "mixolydian" => "mixolydian",
    "lyd" => "lydian", "lydian" => "lydian",
    "phr" => "phrygian", "phrygian" => "phrygian",
    "loc" => "locrian", "locrian" => "locrian"
  }.freeze

  RHYTHM_MAP = {
    "jig" => "jig", "double jig" => "jig", "single jig" => "jig",
    "reel" => "reel",
    "slip jig" => "slip_jig", "slipjig" => "slip_jig",
    "hornpipe" => "hornpipe",
    "polka" => "polka",
    "slide" => "slide",
    "waltz" => "waltz",
    "march" => "march",
    "barndance" => "barndance", "barn dance" => "barndance",
    "strathspey" => "strathspey",
    "three-two" => "three_two", "3/2" => "three_two", "3/2 hornpipe" => "three_two",
    "mazurka" => "mazurka",
    "air" => "air", "slow air" => "air"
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

  module Parser
    module_function

    def parse(raw_input)
      unless raw_input.is_a?(String)
        return failure(:invalid_input, "ABC Notation must be text.")
      end

      if raw_input.bytesize == 0
        return failure(:empty_input, "ABC Notation is empty.")
      end

      if raw_input.bytesize > MAX_INPUT_BYTES
        return failure(:input_too_large, "ABC Notation exceeds maximum allowed size.")
      end

      if raw_input.include?("\0")
        return failure(:invalid_encoding, "ABC Notation contains invalid NUL bytes.")
      end

      unless raw_input.valid_encoding?
        return failure(:invalid_encoding, "ABC Notation is not valid UTF-8.")
      end

      text = raw_input.encode("UTF-8", invalid: :replace, undef: :replace, replace: "")
      title = nil
      key_tonic = nil
      key_mode = nil
      tune_type = nil
      beats_per_bar = nil
      beat_unit = nil
      seen_key = false
      body_lines = []

      text.each_line do |raw_line|
        line = strip_comment(raw_line).strip
        next if line.empty?

        if !seen_key && header_line?(line)
          field = line[0]
          value = line[2..].to_s.strip

          case field
          when "T"
            title = value if title.nil? && !value.empty?
          when "M"
            meter_result = parse_meter(value)
            return meter_result if meter_result.is_a?(Hash) && meter_result[:ok] == false
            beats_per_bar, beat_unit = meter_result if meter_result
          when "R"
            tune_type = parse_rhythm(value) if tune_type.nil? && !value.empty?
          when "K"
            key_result = parse_key(value)
            return key_result if key_result.is_a?(Hash) && key_result[:ok] == false
            key_tonic, key_mode = key_result
            seen_key = true
          end
        elsif seen_key
          next if header_line?(line)
          body_lines << line
        end
      end

      return failure(:missing_title, "ABC Notation could not be parsed: missing T: (Title) header.") if title.nil?
      return failure(:missing_key, "ABC Notation could not be parsed: missing K: (Key) header.") unless seen_key

      body = body_lines.join("\n")
      unless body.match?(/[A-Ga-gzZ]/)
        return failure(:missing_body, "ABC Notation could not be parsed: missing tune body.")
      end

      if beats_per_bar.nil? && beat_unit.nil? && tune_type
        default_ts = DEFAULT_TIME_SIGNATURES[tune_type]
        beats_per_bar, beat_unit = default_ts if default_ts
      end

      length = count_bars(body)

      {
        ok: true,
        attributes: {
          title: title,
          key_tonic: key_tonic,
          key_mode: key_mode,
          tune_type: tune_type,
          beats_per_bar: beats_per_bar,
          beat_unit: beat_unit,
          length: length,
          dots: text.strip
        }
      }
    end

    def header_line?(line)
      line.length >= 2 && line[1] == ":" && line[0] >= "A" && line[0] <= "Z"
    end

    def strip_comment(line)
      idx = line.index("%")
      idx ? line[0...idx] : line
    end

    def parse_meter(value)
      v = value.strip
      return nil if v.empty? || v.casecmp?("none")
      return [ 4, 4 ] if v == "C"
      return [ 2, 2 ] if v == "C|"

      parts = v.split("/", -1)
      if parts.length == 2 && /\A\d+\z/.match?(parts[0].strip) && /\A\d+\z/.match?(parts[1].strip)
        beats = parts[0].strip.to_i
        unit = parts[1].strip.to_i
        if beats > 0 && beats <= 64 && unit > 0 && unit <= 64
          return [ beats, unit ]
        end
      end

      failure(:invalid_meter, "ABC Notation could not be parsed: invalid M: (Time Signature) '#{v}'.")
    end

    def parse_rhythm(value)
      normalized = value.downcase.gsub(/\s+/, " ").strip
      RHYTHM_MAP[normalized] || "other"
    end

    def parse_key(value)
      token = value.split(/\s+/).first.to_s
      if token.empty?
        return failure(:invalid_key, "ABC Notation could not be parsed: empty K: (Key) header.")
      end

      # Linear parse: note letter (A-G) + optional accidental (#/b) + optional mode suffix
      note = token[0]
      unless note >= "A" && note <= "G"
        return failure(:invalid_key, "ABC Notation could not be parsed: invalid K: (Key) '#{token}'.")
      end

      idx = 1
      accidental = ""
      if idx < token.length && (token[idx] == "#" || token[idx] == "b")
        accidental = token[idx]
        idx += 1
      end

      tonic = TONIC_MAP["#{note}#{accidental}"]
      mode_str = token[idx..].to_s.downcase
      mode = MODE_MAP[mode_str]

      if tonic.nil? || mode.nil?
        return failure(:invalid_key, "ABC Notation could not be parsed: unrecognized K: (Key) '#{token}'.")
      end

      [ tonic, mode ]
    end

    # Counts bars in the ABC tune body, expanding repeated sections (|: ... :|) x2
    # and counting 1st/2nd endings (|1 ... :|2 ...) once each rather than doubling the 1st ending.
    def count_bars(body)
      cleaned = strip_inline_markup(body)
      tokens = tokenize_body(cleaned)

      total_bars = 0
      current_bars = []
      first_ending_bars = []
      in_repeat = false
      in_first_ending = false

      flush_section = lambda do |repeated|
        if in_first_ending
          common_count = adjusted_bar_count(current_bars)
          total_bars += (common_count * 2) + first_ending_bars.size
        else
          count = adjusted_bar_count(current_bars)
          total_bars += repeated ? (count * 2) : count
        end
        current_bars = []
        first_ending_bars = []
        in_first_ending = false
      end

      tokens.each do |kind, value|
        case kind
        when :repeat_start
          unless current_bars.empty? && first_ending_bars.empty?
            # Drop a standalone pickup (anacrusis) right before |: (e.g. "A|:", "F3E|:", "B2A2G2|:")
            if first_ending_bars.empty? && current_bars.size == 1 && (total_bars == 0 || current_bars.first <= 2.5)
              current_bars = []
            else
              flush_section.call(false)
            end
          end
          in_repeat = true
        when :repeat_end
          flush_section.call(true)
          in_repeat = false
        when :repeat_both
          flush_section.call(true)
          in_repeat = true
        when :double_bar
          flush_section.call(in_repeat) unless current_bars.empty? && first_ending_bars.empty?
          in_repeat = false
        when :ending_one
          in_first_ending = true
        when :ending_two
          # Second ending bars follow :repeat_end and are played once (in_repeat is false).
          in_first_ending = false
        when :bar
          duration = measure_bar_duration(value)
          if duration > 0
            if in_first_ending
              first_ending_bars << duration
            else
              current_bars << duration
            end
          end
        end
      end

      flush_section.call(in_repeat) unless current_bars.empty? && first_ending_bars.empty?
      total_bars > 0 ? total_bars : nil
    end

    # Drop a leading pickup bar (anacrusis) when a section has multiple bars and the first
    # bar's rhythmic duration is at most half the median bar duration (e.g. "D2|", "d/B/|", "gf|").
    def adjusted_bar_count(bar_durations)
      return 0 if bar_durations.empty?
      return bar_durations.size if bar_durations.size <= 2

      sorted = bar_durations[1..].sort
      median = sorted[sorted.size / 2]
      if median > 0 && bar_durations.first <= (median * 0.5)
        bar_durations.size - 1
      else
        bar_durations.size
      end
    end

    # Strip quoted chord symbols ("G"), decorations (!trill!), and inline headers ([K:D]) linearly.
    def strip_inline_markup(body)
      out = +""
      i = 0
      len = body.length
      while i < len
        ch = body[i]
        if ch == '"'
          i += 1
          i += 1 while i < len && body[i] != '"'
          i += 1 if i < len
        elsif ch == "!"
          # Distinguish ABC 2.1 decorations (!trill!, !fermata!, !+!) from ABC 1.6
          # standalone line breaks (! followed by whitespace/newline, as used by thesession.org).
          j = i + 1
          j += 1 while j < len && body[j].match?(/[A-Za-z0-9_+<>().^-]/)
          if j > i + 1 && j < len && body[j] == "!"
            i = j + 1
          else
            out << "\n"
            i += 1
          end
        elsif ch == "[" && i + 2 < len && body[i + 2] == ":" && body[i + 1] >= "A" && body[i + 1] <= "Z"
          i += 1
          i += 1 while i < len && body[i] != "]"
          i += 1 if i < len
        else
          out << ch
          i += 1
        end
      end
      out
    end

    # Single-pass O(n) tokenizer for barlines, repeats, and bar contents.
    def tokenize_body(text)
      tokens = []
      buf = +""
      i = 0
      len = text.length

      flush_buf = lambda do
        unless buf.empty?
          tokens << [ :bar, buf ]
          buf = +""
        end
      end

      while i < len
        two = text[i, 2]
        if two == "::"
          flush_buf.call
          tokens << [ :repeat_both, "::" ]
          i += 2
        elsif two == "|:"
          flush_buf.call
          tokens << [ :repeat_start, "|:" ]
          i += 2
        elsif two == ":|"
          flush_buf.call
          tokens << [ :repeat_end, ":|" ]
          i += 2
          i += 1 while i < len && text[i] == " "
          if i < len && text[i] == "2"
            tokens << [ :ending_two, ":|2" ]
            i += 1
          elsif text[i, 2] == "[2"
            tokens << [ :ending_two, ":|[2" ]
            i += 2
          end
        elsif two == "||" || two == "|]" || two == "[|"
          flush_buf.call
          tokens << [ :double_bar, two ]
          i += 2
        elsif two == "[2" || two == "|2"
          flush_buf.call
          tokens << [ :ending_two, two ]
          i += 2
        elsif two == "[1" || two == "|1"
          flush_buf.call
          tokens << [ :ending_one, two ]
          i += 2
        elsif text[i] == "|"
          flush_buf.call
          i += 1
        else
          buf << text[i]
          i += 1
        end
      end

      flush_buf.call
      tokens
    end

    # Sums rhythmic durations of notes/rests in a bar (in unit note lengths).
    # Handles multipliers (B3 -> 3.0), divisions (d/ -> 0.5, d/4 -> 0.25, d3/2 -> 1.5),
    # and skips grace notes ({fg}).
    def measure_bar_duration(segment)
      total = 0.0
      i = 0
      len = segment.length
      in_grace = false

      while i < len
        c = segment[i]
        if c == "{"
          in_grace = true
          i += 1
        elsif c == "}"
          in_grace = false
          i += 1
        elsif !in_grace && ((c >= "A" && c <= "G") || (c >= "a" && c <= "g") || c == "z" || c == "Z")
          i += 1
          # Skip octave modifiers (' and ,)
          i += 1 while i < len && (segment[i] == "'" || segment[i] == ",")

          num = 0
          while i < len && segment[i] >= "0" && segment[i] <= "9"
            num = (num * 10) + (segment[i].ord - 48)
            i += 1
          end
          num = 1 if num == 0

          den = 1
          if i < len && segment[i] == "/"
            slashes = 0
            while i < len && segment[i] == "/"
              slashes += 1
              i += 1
            end
            explicit_den = 0
            while i < len && segment[i] >= "0" && segment[i] <= "9"
              explicit_den = (explicit_den * 10) + (segment[i].ord - 48)
              i += 1
            end
            den = explicit_den > 0 ? explicit_den : (2**slashes)
          end

          total += num.to_f / den
        else
          i += 1
        end
      end

      total
    end

    def failure(code, message)
      { ok: false, error_code: code.to_s, error_message: message }
    end
  end
end
