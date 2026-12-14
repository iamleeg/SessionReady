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

module Music
  # Builds a complete, renderable ABC document from a thesession.org TuneEntry and SettingEntry,
  # adding standard headers (X:, T:, R:, M:, K:) and normalizing ABC 1.6 standalone '!' line breaks.
  module TheSessionSettingFormatter
    module_function

    def build_abc_document(entry, setting)
      lines = [ "X:1", "T:#{entry.name}" ]
      lines << "R:#{entry.tune_type}" if entry.tune_type && !entry.tune_type.empty?
      lines << "M:#{setting.meter}" if setting.meter && !setting.meter.empty?
      lines << "K:#{setting.key}" if setting.key && !setting.key.empty?
      lines << normalize_line_breaks(setting.abc.to_s)
      lines.join("\n")
    end

    # Converts ABC 1.6 standalone '!' line breaks (used by thesession.org) to '\n'
    # while preserving ABC 2.1 decorations like '!trill!' or '!fermata!'.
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
  end
end
