module Persistence
  class ActiveRecordTunebookRepository < Music::Ports::TunebookRepository
    def find_by_id(id)
      record = TunebookRecord.includes(:tunes).find_by(id: id)
      return nil unless record

      to_domain(record)
    end

    def add_tune(tunebook_id, tune)
      raise ArgumentError, "Expected a Music::Tune" unless tune.is_a?(Music::Tune)

      record = TunebookRecord.find(tunebook_id)
      tune_record = record.tunes.create!(title: tune.title)
      Music::Tune.new(id: tune_record.id, title: tune_record.title)
    end

    private

    def to_domain(record)
      tunes = record.tunes.map { |t| Music::Tune.new(id: t.id, title: t.title) }
      Music::Tunebook.new(id: record.id, tunes: tunes)
    end
  end
end
