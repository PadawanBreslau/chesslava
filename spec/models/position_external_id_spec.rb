require "rails_helper"

RSpec.describe Position do
  it "allows positions without external IDs" do
    expect { create_list(:position, 2, external_id: nil) }.to change(Position, :count).by(2)
  end

  it "enforces external ID uniqueness even when model validations are bypassed" do
    existing = create(:position, external_id: "stVYb")
    other = create(:position)

    expect do
      Position.transaction(requires_new: true) { other.update_column(:external_id, existing.external_id) }
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end
end
