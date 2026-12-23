class AddRatingBoundsToLevels < ActiveRecord::Migration[8.1]
  def change
    change_table :levels, bulk: true do |t|
      t.integer :min_rating
      t.integer :max_rating
    end
  end
end
