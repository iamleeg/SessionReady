class AddDetailsToTunes < ActiveRecord::Migration[8.1]
  def change
    add_column :tunes, :key_signature, :string
    add_column :tunes, :time_signature, :string
    add_column :tunes, :tune_type, :string
    add_column :tunes, :length, :integer
    add_column :tunes, :dots, :text
    add_column :tunes, :last_practiced, :string
    add_column :tunes, :confidence, :integer
    add_index :tunes, [ :tunebook_id, :title ], unique: true
  end
end
