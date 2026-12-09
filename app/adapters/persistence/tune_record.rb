module Persistence
  class TuneRecord < ApplicationRecord
    self.table_name = "tunes"

    belongs_to :tunebook, class_name: "Persistence::TunebookRecord", foreign_key: :tunebook_id

    enum :key_tonic, Music::TonicNote::VALUES.each_with_index.to_h, prefix: :tonic
    enum :key_mode, Music::Mode::VALUES.each_with_index.to_h, prefix: :mode
    enum :tune_type, Music::TuneType::VALUES.each_with_index.to_h, prefix: :type
  end
end
