class Users::Create < ActiveInteraction::Base
  include Validations::StringArrayValidator

  hash :params do
    string :name
    string :patronymic
    string :surname
    string :email
    integer :age
    string :nationality
    string :country
    string :gender
    array :interests, default: []
    string :skills, default: ""
  end

  validate :email_format
  validate :email_must_be_unique
  validate :age_range
  validate :gender_value
  validate :interests_must_be_strings

  def execute
    user_full_name = "#{params['surname']} #{params['name']} #{params['patronymic']}"
    user_params = params.except(:interests, :skills)
    user = User.create(user_params.merge(user_full_name: user_full_name))

    # TODO Есть вопрос что делать если нет такого интереса
    interests = Interest.where(name: params["interests"])
    user.interests << interests if interests.any?

    # TODO Есть вопрос что делать если нет такого скила
    skill_names = params[:skills].split(",").map(&:strip).reject(&:empty?)
    skills = Skill.where(name: skill_names)
    user.skills << skills if skills.any?
    user
  end

  private

  def email_must_be_unique
    errors.add(:email, "already taken") if User.exists?(email: params[:email])
  end

  def email_format
    unless params[:email] =~ URI::MailTo::EMAIL_REGEXP
      errors.add(:email, "is invalid")
    end
  end

  def age_range
    unless params[:age].between?(1, 90)
      errors.add(:age, "must be between 1 and 90")
    end
  end

  def gender_value
    unless %w[male female].include?(params[:gender])
      errors.add(:gender, "must be 'male' or 'female'")
    end
  end

  def interests_must_be_strings
    string_array_validation :interests
  end
end
