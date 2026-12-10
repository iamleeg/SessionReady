class AddDotsDisplayModeToMusicians < ActiveRecord::Migration[8.1]
  def change
    add_column :musicians, :dots_display_mode, :string, default: "sheet_music", null: false
  end
end
