class CreateTheSessionCacheTables < ActiveRecord::Migration[8.1]
  def change
    create_table :the_session_tunes do |t|
      t.integer :tune_id, null: false
      t.string :name, null: false
      t.string :tune_type
      t.timestamps
    end
    add_index :the_session_tunes, :tune_id, unique: true

    create_table :the_session_settings do |t|
      t.integer :setting_id, null: false
      t.integer :tune_id, null: false
      t.string :key
      t.string :meter
      t.text :abc, null: false
      t.timestamps
    end
    add_index :the_session_settings, :setting_id, unique: true
    add_index :the_session_settings, :tune_id
  end
end
