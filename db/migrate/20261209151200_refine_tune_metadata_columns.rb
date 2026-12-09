class RefineTuneMetadataColumns < ActiveRecord::Migration[8.1]
  def change
    remove_column :tunes, :key_signature, :string
    remove_column :tunes, :time_signature, :string
    remove_column :tunes, :tune_type, :string

    add_column :tunes, :key_tonic, :integer
    add_column :tunes, :key_mode, :integer
    add_column :tunes, :tune_type, :integer
    add_column :tunes, :beats_per_bar, :integer
    add_column :tunes, :beat_unit, :integer
  end
end
