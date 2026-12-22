module StudioLocale
  DEFAULT = "en".freeze
  CATALOG_PATH = Rails.root.join("app/frontend/locales")
  LANGUAGES = JSON.parse(CATALOG_PATH.join("languages.json").read).keys.freeze
  TAXONOMY = JSON.parse(CATALOG_PATH.join("taxonomy.json").read).freeze

  def self.resolve(language)
    LANGUAGES.include?(language) ? language : DEFAULT
  end

  def self.taxonomy_name(kind, slug, name)
    TAXONOMY.dig(kind, slug, I18n.locale.to_s) || name
  end
end
