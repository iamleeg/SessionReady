module Persistence
  class TunebookRecord < ApplicationRecord
    self.table_name = "tunebooks"

    belongs_to :musician, class_name: "Persistence::MusicianRecord", foreign_key: :musician_id
    has_many :tunes, class_name: "Persistence::TuneRecord", foreign_key: :tunebook_id, dependent: :destroy
  end
end
