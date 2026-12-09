class CreateAuthenticationAndTunebookTables < ActiveRecord::Migration[8.1]
  def change
    create_table :musicians do |t|
      t.string :username, null: false
      t.string :credential_digest, null: false
      t.timestamps
    end
    add_index :musicians, :username, unique: true

    create_table :tunebooks do |t|
      t.references :musician, null: false, foreign_key: true, index: { unique: true }
      t.timestamps
    end

    create_table :contexts do |t|
      t.references :musician, null: false, foreign_key: true
      t.timestamps
    end
  end
end
