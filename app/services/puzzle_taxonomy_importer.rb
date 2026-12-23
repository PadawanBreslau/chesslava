class PuzzleTaxonomyImporter
  def self.call
    new.call
  end

  def call
    catalog = JSON.parse(Rails.root.join("db/puzzle_taxonomy.json").read)
    Category.transaction do
      catalog.each.with_index(1) { |entry, ordinal| import_category(entry, ordinal) }
    end
  end

  private

  def import_category(entry, ordinal)
    category = Category.find_or_create_by!(slug: entry.fetch("slug")) do |record|
      record.assign_attributes(name: entry.fetch("name"), ordinal_number: ordinal)
    end
    entry.fetch("subcategories").each.with_index(1) { |slug, index| import_subcategory(category, slug, index) }
  end

  def import_subcategory(category, slug, ordinal)
    Subcategory.find_or_create_by!(category: category, slug: slug) do |record|
      name = StudioLocale::TAXONOMY.fetch("subcategories").fetch("#{category.slug}/#{slug}").fetch("en")
      record.assign_attributes(name: name, ordinal_number: ordinal)
    end
  end
end
