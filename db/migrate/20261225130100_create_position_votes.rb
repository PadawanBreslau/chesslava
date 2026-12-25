class CreatePositionVotes < ActiveRecord::Migration[8.1]
  def up
    return if table_exists?(:position_votes)

    add_column :positions, :average_vote, :decimal, precision: 4, scale: 2

    create_table :position_votes, id: :uuid do |t|
      t.references :position, type: :uuid, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :account, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.integer :stars, null: false
      t.timestamps

      t.index [ :position_id, :account_id ], unique: true
      t.check_constraint "stars BETWEEN 1 AND 5", name: "position_votes_stars_range"
    end
  end

  def down
    drop_table :position_votes
    remove_column :positions, :average_vote
  end
end
