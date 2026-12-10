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

module SuggestionsHelper
  def format_practice_date(last_practised)
    return nil if last_practised.blank?

    Time.parse(last_practised.to_s).strftime("%Y-%m-%d")
  rescue ArgumentError
    last_practised.to_s
  end

  # Custom properties for .tune-title, which sizes the title to fill its space: the
  # longest line, in characters, when the title is broken over one, two or three lines.
  def tune_title_style(title)
    words = title.to_s.split
    { one: 1, two: 2, three: 3 }.map { |name, lines| "--#{name}: #{[ longest_line(words, lines), 1 ].max}" }.join("; ")
  end

  def tune_meter_label(tune)
    type = tune.tune_type && Music::TuneType::LABELS.fetch(tune.tune_type)
    time = "#{tune.beats_per_bar}/#{tune.beat_unit}" if tune.beats_per_bar && tune.beat_unit
    type && time ? "#{type} (#{time})" : type || time
  end

  def tune_key_label(tune)
    return unless tune.key_tonic && tune.key_mode

    "#{Music::TonicNote::LABELS.fetch(tune.key_tonic)} #{Music::Mode::LABELS.fetch(tune.key_mode)}"
  end

  # Attributes that let a control respond to a Shortcut, if the Musician wants them.
  def shortcut_attributes(suggestion, action, key)
    return {} unless suggestion.shortcuts.include?(action)

    { aria: { keyshortcuts: key }, data: { practice_shortcuts_target: "action", shortcut: key } }
  end

  private

  def longest_line(words, lines)
    return words.join(" ").length if lines == 1 || words.size < 2

    (1...words.size).map do |split|
      [ words.take(split).join(" ").length, longest_line(words.drop(split), lines - 1) ].max
    end.min
  end
end
