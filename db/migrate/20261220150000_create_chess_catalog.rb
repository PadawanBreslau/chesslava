class CreateChessCatalog < ActiveRecord::Migration[8.1]
  def change
    create_positions
    create_taxonomy
    create_position_links(:categories)
    create_position_links(:levels)
    create_position_links(:subcategories)
  end

  private

  def create_positions
    create_table :positions, id: :uuid do |t|
      t.integer :ordinal_number, null: false, index: { unique: true }
      t.jsonb :metadata, default: {}
      t.string :fen, null: false, index: { unique: true }
      t.string :solution
      t.timestamps
    end
  end

  def create_taxonomy
    create_table :levels, id: :uuid do |t|
      taxonomy_columns(t)
      t.integer :ordinal_value, null: false
      t.index :slug, unique: true
    end

    create_table :categories, id: :uuid do |t|
      taxonomy_columns(t)
      t.string :description_en
      t.index :slug, unique: true
    end

    create_table :subcategories, id: :uuid do |t|
      taxonomy_columns(t)
      t.string :description_en
      t.references :category, type: :uuid, null: false, foreign_key: true, index: false
      t.index [ :category_id, :slug ], unique: true
    end
  end

  def taxonomy_columns(t)
    t.string :name, null: false
    t.string :slug, null: false
    t.string :description
    t.timestamps
  end

  def create_position_links(table)
    create_join_table :positions, table, column_options: { type: :uuid, foreign_key: { on_delete: :cascade } } do |t|
      reference = :"#{table.to_s.singularize}_id"
      t.index [ :position_id, reference ], unique: true
      t.index reference
    end
  end
end
