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
