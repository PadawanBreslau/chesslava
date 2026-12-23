class LevelCatalog
  LEVELS = {
    "beginner" => [ 0..1000, "Simple one-move tactics." ],
    "novice" => [ 1001..1300, "Basic tactical patterns." ],
    "intermediate" => [ 1301..1600, "Short combinations." ],
    "advanced" => [ 1601..1900 ],
    "expert" => [ 1901..2199 ],
    "master" => [ 2200.. ]
  }.freeze

  def self.call
    Level.transaction do
      LEVELS.each.with_index(1) { |(slug, definition), ordinal| define_level(slug, *definition, ordinal: ordinal) }
    end
  end

  def self.define_level(slug, ratings, description = nil, ordinal:)
    level = Level.find_or_initialize_by(slug: slug) do |record|
      record.name = StudioLocale::TAXONOMY.fetch("levels").fetch(slug).fetch("en")
      record.description = description
    end
    level.update!(ordinal_value: ordinal, min_rating: ratings.begin, max_rating: ratings.end)
  end
  private_class_method :define_level
end
