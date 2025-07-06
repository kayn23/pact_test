require 'rails_helper'

RSpec.describe Users::Create, type: :interaction do
  let!(:interest1) { create(:interest, name: 'Music') }
  let!(:interest2) { create(:interest, name: 'Sports') }
  let!(:skill1) { create(:skill, name: "Ruby") }
  let!(:skill2) { create(:skill, name: 'JavaScript') }

  let(:valid_params) do
    {
      surname: "Ivanov",
      name: "Ivan",
      patronymic: "Ivanovich",
      email: "ivan@example.com",
      age: 30,
      nationality: "Russian",
      country: "Russia",
      gender: "male",
      interests: [ "Music", "Sports" ],
      skills: "Ruby, JavaScript"
    }
  end

  it "creates a user with correct attributes" do
    result = described_class.run(params: valid_params)
    expect(result).to be_valid
    user = User.find_by(email: valid_params[:email])
    expect(user).not_to be_nil
    expect(user.user_full_name).to eq("Ivanov Ivan Ivanovich")
    expect(user.age).to eq(30)
    expect(user.gender).to eq("male")
  end

  describe 'interests' do
    it "assigns interests to the user" do
      result = described_class.run(params: valid_params)
      user = result.result
      expect(user.interests.map(&:name)).to contain_exactly("Music", "Sports")
    end

    it "interests invalid format" do
      result = described_class.run(params: valid_params.merge(interests: [ 1, 2 ]))
      expect(result).not_to be_valid
      expect(result.errors.messages[:interests]).to include(/must contain only strings/)
    end
  end

  it "assigns skills to the user" do
    result = described_class.run(params: valid_params)
    user = result.result
    expect(user.skills.map(&:name)).to contain_exactly("Ruby", "JavaScript")
  end

  it "validates presence of required params" do
    result = described_class.run(params: valid_params.except(:email))
    expect(result).not_to be_valid
    expect(result.errors.messages[:'params.email']).to include(/required/)
  end

  it "validates email format" do
    invalid_params = valid_params.merge(email: "invalid_email")
    result = described_class.run(params: invalid_params)
    expect(result).not_to be_valid
    expect(result.errors.messages[:email]).to include("is invalid")
  end

  it "validates age range" do
    invalid_params = valid_params.merge(age: 150)
    result = described_class.run(params: invalid_params)
    expect(result).not_to be_valid
    expect(result.errors.messages[:age]).to include("must be between 1 and 90")
  end

  it "validates gender inclusion" do
    invalid_params = valid_params.merge(gender: "unknown")
    result = described_class.run(params: invalid_params)
    expect(result).not_to be_valid
    expect(result.errors.messages[:gender]).to include("must be 'male' or 'female'")
  end

  it "validates uniqueness of email" do
    User.create!(valid_params.except(:interests, :skills).merge(user_full_name: "#{valid_params[:surname]} #{valid_params[:name]} #{valid_params[:patronymic]}"))
    result = described_class.run(params: valid_params)
    expect(result).not_to be_valid
    expect(result.errors.messages[:email]).to include("already taken")
  end
end
