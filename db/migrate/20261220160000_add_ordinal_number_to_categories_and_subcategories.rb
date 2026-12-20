class AddOrdinalNumberToCategoriesAndSubcategories < ActiveRecord::Migration[8.1]
  def up
    add_ordinal_number(:categories)
    add_ordinal_number(:subcategories)
  end

  def down
    remove_column :subcategories, :ordinal_number
    remove_column :categories, :ordinal_number
  end

  private

  def add_ordinal_number(table)
    add_column table, :ordinal_number, :integer
    execute <<~SQL.squish
      UPDATE #{table} SET ordinal_number = numbered.position
      FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY created_at, id) AS position FROM #{table}) numbered
      WHERE #{table}.id = numbered.id
    SQL
    change_column_null table, :ordinal_number, false
  end
end
