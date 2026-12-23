module StudioLocale
  DEFAULT = "en".freeze
  CATALOG_PATH = Rails.root.join("app/frontend/locales")
  LANGUAGES = JSON.parse(CATALOG_PATH.join("languages.json").read).keys.freeze
  GREEK = JSON.parse(CATALOG_PATH.join("el.json").read).freeze
  TAXONOMY = JSON.parse(CATALOG_PATH.join("taxonomy.json").read).each do |kind, entries|
    entries.each { |slug, labels| labels["el"] = GREEK.fetch("taxonomy").fetch(kind).fetch(slug) }
  end.freeze

  def self.resolve(language)
    LANGUAGES.include?(language) ? language : DEFAULT
  end

  def self.taxonomy_name(kind, slug, name)
    TAXONOMY.dig(kind, slug, I18n.locale.to_s) || name
  end
end
