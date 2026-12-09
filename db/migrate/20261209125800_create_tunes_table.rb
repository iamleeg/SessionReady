class CreateTunesTable < ActiveRecord::Migration[8.1]
  def change
    create_table :tunes do |t|
      t.references :tunebook, null: false, foreign_key: true
      t.string :title, null: false
      t.timestamps
    end
  end
end
