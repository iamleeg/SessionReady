module Music
  class Tune
    CONFIDENCE_LABELS = {
      1 => "Still needs work",
      2 => "Went OK",
      3 => "Nailed it!"
    }.freeze

    attr_reader :id, :title, :key_tonic, :key_mode, :tune_type, :beats_per_bar, :beat_unit,
                :length, :dots, :last_practiced, :confidence

    def initialize(
      title:,
      key_tonic: nil,
      key_mode: nil,
      tune_type: nil,
      beats_per_bar: nil,
      beat_unit: nil,
      length: nil,
      dots: nil,
      last_practiced: nil,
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
      @last_practiced = last_practiced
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
