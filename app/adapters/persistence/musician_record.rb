module Persistence
  class MusicianRecord < ApplicationRecord
    self.table_name = "musicians"

    has_one :tunebook, class_name: "Persistence::TunebookRecord", foreign_key: :musician_id, dependent: :destroy
    has_many :sign_ins, class_name: "Persistence::SignInRecord", foreign_key: :musician_id, dependent: :destroy
  end
end
