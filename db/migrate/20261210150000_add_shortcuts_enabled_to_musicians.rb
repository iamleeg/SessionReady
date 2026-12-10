class AddShortcutsEnabledToMusicians < ActiveRecord::Migration[8.1]
  def change
    add_column :musicians, :shortcuts_enabled, :boolean, default: true, null: false
  end
end
