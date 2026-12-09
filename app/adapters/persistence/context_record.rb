module Persistence
  class ContextRecord < ApplicationRecord
    self.table_name = "contexts"

    belongs_to :musician, class_name: "Persistence::MusicianRecord", foreign_key: :musician_id
  end
end
