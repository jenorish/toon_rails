# frozen_string_literal: true

RSpec.describe ToonRails::Parser do
  it "parses multi-line TOON into a hash" do
    text = <<~TOON
      reviews [2] {
        id, customer, rating, comment, verified
      }:
      201, Developer Creation, 5, Hello World, true
      202, Ram, 4, developer, false
    TOON

    result = described_class.parse(text)

    expect(result).to have_key("reviews")
    expect(result["reviews"].size).to eq(2)
    expect(result["reviews"].first["id"]).to eq(201)
    expect(result["reviews"].first["verified"]).to eq(true)
  end

  it "parses single-line header TOON" do
    text = "reviews { id, rating }:" + "
" + "1, 5" + "
"
    result = described_class.parse(text)
    expect(result["reviews"].first["rating"]).to eq(5)
  end

  it "raises ParseError on empty payload" do
    expect { described_class.parse("
") }.to raise_error(ToonRails::ParseError)
  end
end
