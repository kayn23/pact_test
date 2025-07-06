FactoryBot.define do
  factory :user do
    email { Faker::Internet.email }
    name { Faker::Name.first_name }
    patronymic { Faker::Name.last_name }
    surname { Faker::Name.last_name }
    age { rand(18..60) }
    nationality { Faker::Nation.nationality }
    country { Faker::Address.country }
    gender { %w[male female].sample }

    # Создаем связанные интересы после создания пользователя
    transient do
      interests_names { [ 'Music', 'Sports', 'Art' ] }
      skills_names { [ 'Ruby', 'Rails', 'SQL' ] }
    end

    after(:create) do |user, evaluator|
      evaluator.interests_names.each do |name|
        interest = Interest.find_or_create_by!(name: name)
        user.interests << interest
      end

      evaluator.skills_names.each do |name|
        skill = create(:skill, name: name)
        user.skills << skill
      end
    end
  end
end
