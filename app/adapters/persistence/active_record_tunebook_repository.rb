module Persistence
  class ActiveRecordTunebookRepository < Music::Ports::TunebookRepository
    def find_by_id(id)
      record = TunebookRecord.includes(:tunes).find_by(id: id)
      return nil unless record

      to_domain(record)
    end

    def add_tune(tunebook_id, tune)
      raise Music::ContractError, "Expected a Music::Tune" unless tune.is_a?(Music::Tune)

      record = TunebookRecord.find(tunebook_id)
      tune_record = record.tunes.create!(
        title: tune.title,
        key_tonic: tune.key_tonic,
        key_mode: tune.key_mode,
        tune_type: tune.tune_type,
        beats_per_bar: tune.beats_per_bar,
        beat_unit: tune.beat_unit,
        length: tune.length,
        dots: tune.dots,
        last_practiced: tune.last_practiced,
        confidence: tune.confidence
      )
      tune_to_domain(tune_record)
    rescue ActiveRecord::RecordNotUnique
      raise Music::ContractError, "Invariant violated: Tunebook.tunes->isUnique(t | t.title)"
    end

    def record_practice(tunebook_id, tune_id, last_practiced:, confidence:)
      record = TunebookRecord.find(tunebook_id)
      tune_record = record.tunes.find(tune_id)
      tune_record.update!(last_practiced: last_practiced, confidence: confidence)
      tune_to_domain(tune_record)
    end

    private

    def to_domain(record)
      tunes = record.tunes.map { |t| tune_to_domain(t) }
      Music::Tunebook.new(id: record.id, tunes: tunes)
    end

    def tune_to_domain(t)
      Music::Tune.new(
        id: t.id,
        title: t.title,
        key_tonic: t.key_tonic,
        key_mode: t.key_mode,
        tune_type: t.tune_type,
        beats_per_bar: t.beats_per_bar,
        beat_unit: t.beat_unit,
        length: t.length,
        dots: t.dots,
        last_practiced: t.last_practiced,
        confidence: t.confidence
      )
    end
  end
end
