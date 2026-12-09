module Persistence
  class TunebookRecord < ApplicationRecord
    self.table_name = "tunebooks"

    belongs_to :musician, class_name: "Persistence::MusicianRecord", foreign_key: :musician_id
  end
end
