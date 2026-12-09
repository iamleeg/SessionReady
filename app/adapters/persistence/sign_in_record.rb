module Persistence
  class SignInRecord < ApplicationRecord
    self.table_name = "sign_ins"

    belongs_to :musician, class_name: "Persistence::MusicianRecord", foreign_key: :musician_id
  end
end
