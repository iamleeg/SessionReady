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

require "delegate"

module Practising
  module Roles
    # DCI Role played by Music::Tune during UC08 (Disclose Dots).
    # Enforces OCL pre/postconditions on NotatedTune::discloseDots:
    # - pre:  not tune.dots.oclIsUndefined() and tune.dots.size() > 0
    # - post: result.size() > 0 and (scope = DisclosureScope::full implies result = tune.dots)
    class NotatedTune < SimpleDelegator
      PREVIEW_BAR_COUNT = 4
      BARLINE_PATTERN = /(\|\:|:\||::|\|\||\|\]|\[\||\|)/

      def disclose_dots(scope:)
        unless dots.is_a?(String) && !dots.strip.empty?
          raise ContractError, "Precondition violated: not tune.dots.oclIsUndefined() and tune.dots.size() > 0"
        end

        unless DisclosureScope.valid?(scope)
          raise ContractError, "Precondition violated: scope must be a valid DisclosureScope"
        end

        result =
          if scope == DisclosureScope::FULL
            dots
          else
            extract_first_bars(dots, PREVIEW_BAR_COUNT)
          end

        if result.nil? || result.empty? || (scope == DisclosureScope::FULL && result != dots)
          raise ContractError, "Postcondition violated: result.size() > 0 and full scope equals tune.dots"
        end

        result
      end

      # Builds a complete ABC string with M: and K: headers (when absent) and converts
      # ABC 1.6 standalone '!' line breaks to newlines so abcjs renders all bars and staves.
      def renderable_abc(fragment)
        normalized = normalize_line_breaks(fragment)

        if normalized.match?(/^K:/m)
          if !normalized.match?(/^M:/m) && beats_per_bar && beat_unit
            normalized = normalized.sub(/^(K:)/m, "M:#{beats_per_bar}/#{beat_unit}\n\\1")
          end
          return normalized
        end

        headers = []
        headers << "X:1"
        headers << "T:#{title}"
        if beats_per_bar && beat_unit
          headers << "M:#{beats_per_bar}/#{beat_unit}"
        end
        if key_tonic && key_mode
          headers << "K:#{key_tonic}#{abc_mode_suffix(key_mode)}"
        else
          headers << "K:C"
        end

        "#{headers.join("\n")}\n#{normalized}"
      end

      private

      # Converts ABC 1.6 standalone '!' line breaks (as used by thesession.org) to '\n'
      # while preserving valid ABC 2.1 decorations like '!trill!' or '!fermata!'.
      def normalize_line_breaks(text)
        out = +""
        i = 0
        len = text.length
        while i < len
          if text[i] == "!"
            j = i + 1
            j += 1 while j < len && text[j].match?(/[A-Za-z0-9_+<>().^-]/)
            if j > i + 1 && j < len && text[j] == "!"
              out << text[i..j]
              i = j + 1
            else
              out << "\n"
              i += 1
              i += 1 while i < len && text[i] == " "
            end
          else
            out << text[i]
            i += 1
          end
        end
        out
      end

      def extract_first_bars(raw_abc, max_bars)
        lines = normalize_line_breaks(raw_abc).lines
        header_lines = []
        body_lines = []
        in_body = false

        lines.each do |line|
          if !in_body && (line.match?(/^[A-Za-z]:/) || line.lstrip.start_with?("%") || line.strip.empty?)
            header_lines << line
          else
            in_body = true
            body_lines << line
          end
        end

        body = body_lines.join
        preview_body = slice_bars(body, max_bars)
        return raw_abc if preview_body.strip.empty?

        if header_lines.any?
          "#{header_lines.join}#{preview_body}"
        else
          preview_body
        end
      end

      def slice_bars(body, max_bars)
        tokens = body.split(BARLINE_PATTERN)
        output = +""
        completed_bars = 0
        pending_notes = false

        tokens.each do |token|
          next if token.empty?

          if token.match?(/\A#{BARLINE_PATTERN}\z/)
            output << token
            if pending_notes
              completed_bars += 1
              pending_notes = false
              break if completed_bars >= max_bars
            end
          else
            output << token
            pending_notes = true if token.match?(/[A-Ga-gzZ]/)
          end
        end

        output.strip
      end

      def abc_mode_suffix(mode)
        case mode
        when "major" then "maj"
        when "minor" then "min"
        when "dorian" then "dor"
        when "mixolydian" then "mix"
        when "lydian" then "lyd"
        when "phrygian" then "phr"
        when "locrian" then "loc"
        else ""
        end
      end
    end
  end
end
