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
  class Tune
    CONFIDENCE_LABELS = {
      1 => "Still needs work",
      2 => "Went OK",
      3 => "Nailed it!"
    }.freeze

    attr_reader :id, :title, :key_tonic, :key_mode, :tune_type, :beats_per_bar, :beat_unit,
                :length, :dots, :last_practised, :confidence

    def initialize(
      title:,
      key_tonic: nil,
      key_mode: nil,
      tune_type: nil,
      beats_per_bar: nil,
      beat_unit: nil,
      length: nil,
      dots: nil,
      last_practised: nil,
      confidence: nil,
      id: nil
    )
      @id = id
      @title = title
      @key_tonic = key_tonic
      @key_mode = key_mode
      @tune_type = tune_type
      @beats_per_bar = beats_per_bar
      @beat_unit = beat_unit
      @length = length
      @dots = dots
      @last_practised = last_practised
      @confidence = confidence
      check_invariants!
    end

    def title_only?
      key_tonic.nil? && key_mode.nil? && tune_type.nil? &&
        beats_per_bar.nil? && beat_unit.nil? && length.nil? && dots.nil?
    end

    private

    # OCL invariants from SessionReady model (Music::Tune):
    # - inv: self.title.size() > 0
    # - inv: self.length.oclIsUndefined() or self.length > 0
    # - inv: self.keyTonic.oclIsUndefined() = self.keyMode.oclIsUndefined()
    # - inv: self.beatsPerBar.oclIsUndefined() = self.beatUnit.oclIsUndefined()
    # - inv: self.beatsPerBar.oclIsUndefined() or (self.beatsPerBar > 0 and self.beatUnit > 0)
    def check_invariants!
      unless title.is_a?(String) && title.strip.size > 0
        raise ContractError, "Invariant violated: Tune.title.size() > 0"
      end

      unless length.nil? || (length.is_a?(Integer) && length > 0)
        raise ContractError, "Invariant violated: Tune.length.oclIsUndefined() or Tune.length > 0"
      end

      if key_tonic.nil? != key_mode.nil?
        raise ContractError, "Invariant violated: Tune.keyTonic.oclIsUndefined() = Tune.keyMode.oclIsUndefined()"
      end

      if !key_tonic.nil? && !Music::TonicNote.valid?(key_tonic)
        raise ContractError, "Invariant violated: Tune.keyTonic must be a valid TonicNote"
      end

      if !key_mode.nil? && !Music::Mode.valid?(key_mode)
        raise ContractError, "Invariant violated: Tune.keyMode must be a valid Mode"
      end

      if !tune_type.nil? && !Music::TuneType.valid?(tune_type)
        raise ContractError, "Invariant violated: Tune.tuneType must be a valid TuneType"
      end

      if beats_per_bar.nil? != beat_unit.nil?
        raise ContractError, "Invariant violated: Tune.beatsPerBar.oclIsUndefined() = Tune.beatUnit.oclIsUndefined()"
      end

      unless beats_per_bar.nil? || (beats_per_bar.is_a?(Integer) && beats_per_bar > 0 && beat_unit.is_a?(Integer) && beat_unit > 0)
        raise ContractError, "Invariant violated: Tune.beatsPerBar > 0 and Tune.beatUnit > 0"
      end

      unless confidence.nil? || (confidence.is_a?(Integer) && confidence >= 1 && confidence <= 3)
        raise ContractError, "Invariant violated: Tune.confidence.oclIsUndefined() or (Tune.confidence >= 1 and Tune.confidence <= 3)"
      end
    end
  end
end
