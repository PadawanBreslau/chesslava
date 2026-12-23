require "rails_helper"

RSpec.describe "Greek translation catalog" do
  let(:catalog) { StudioLocale::GREEK }
  let(:path) { Rails.root.join("app/frontend/locales") }

  it "covers every interface and worksheet message with the same placeholders" do
    messages = %w[studio positions settings worksheet].reduce({}) do |all, name|
      all.merge(JSON.parse(path.join("#{name}.json").read))
    end
    expect(catalog.fetch("messages").keys).to contain_exactly(*messages.keys)
    messages.each do |key, translations|
      greek = catalog.fetch("messages").fetch(key)
      expect(greek).to be_present
      expect(greek.scan(/\{\w+\}/).sort).to eq(translations.fetch("en").scan(/\{\w+\}/).sort)
    end
  end

  it "covers every taxonomy entry" do
    original = JSON.parse(path.join("taxonomy.json").read)
    original.each do |kind, entries|
      expect(catalog.fetch("taxonomy").fetch(kind).keys).to contain_exactly(*entries.keys)
      expect(catalog.fetch("taxonomy").fetch(kind).values).to all(be_present)
    end
  end

  it "defines Greek piece notation" do
    notation = JSON.parse(path.join("notation.json").read)
    expect(notation.fetch("el")).to eq("N" => "Ι", "B" => "Α", "R" => "Π", "Q" => "Β", "K" => "Ρ")
  end
end
