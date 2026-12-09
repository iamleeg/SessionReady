class RenameContextsToSignIns < ActiveRecord::Migration[8.1]
  def change
    rename_table :contexts, :sign_ins
  end
end
