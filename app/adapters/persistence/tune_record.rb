module Persistence
  class TuneRecord < ApplicationRecord
    self.table_name = "tunes"

    belongs_to :tunebook, class_name: "Persistence::TunebookRecord", foreign_key: :tunebook_id
  end
end
