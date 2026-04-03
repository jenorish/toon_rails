# frozen_string_literal: true

RSpec.describe ToonRails::Serializer do
  it "serializes hash into TOON" do
    data = {
      "reviews" => [
        { "id" => 1, "rating" => 5 },
        { "id" => 2, "rating" => 4 }
      ]
    }

    toon = described_class.serialize(data)

    expect(toon).to include("reviews [2]")
    expect(toon).to include("id, rating")
    expect(toon).to include("1, 5")
  end

  it "handles single object by converting it to one row" do
    data = { "review" => { "id" => 9, "rating" => 3 } }
    toon = described_class.serialize(data)
    expect(toon).to include("review [1]")
    expect(toon).to include("9, 3")
  end
end
