require "rails_helper"

class TestInteraction < ActiveInteraction::Base
  include Validations::StringArrayValidator

  hash :params do
    array :interests, default: []
  end

  validate :validate_interests

  def execute; end

  def validate_interests
    string_array_validation(:interests)
  end
end

RSpec.describe Validations::StringArrayValidator do
  subject { TestInteraction.run(params: { interests: interests }) }

  context "when all values are strings" do
    let(:interests) { [ "reading", "coding", "traveling" ] }

    it "is valid" do
      expect(subject).to be_valid
    end
  end

  context "when at least one value is not a string" do
    let(:interests) { [ "reading", 123, nil ] }

    it "is invalid" do
      expect(subject).not_to be_valid
      expect(subject.errors[:interests]).to include("must contain only strings")
    end
  end
end
