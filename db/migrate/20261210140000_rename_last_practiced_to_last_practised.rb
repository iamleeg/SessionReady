class RenameLastPracticedToLastPractised < ActiveRecord::Migration[8.1]
  def change
    rename_column :tunes, :last_practiced, :last_practised
  end
end
