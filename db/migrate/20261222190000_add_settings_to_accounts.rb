class AddSettingsToAccounts < ActiveRecord::Migration[8.1]
  def change
    change_table :accounts, bulk: true do |t|
      t.string :creator_name
      t.string :creator_club
      t.string :creator_role
      t.string :creator_contact
      t.text :printable_footer_note
      t.string :preferred_language, default: "en", null: false
      t.string :notation, default: "letters", null: false
      t.string :board_theme, default: "terracotta", null: false
    end
  end
end
