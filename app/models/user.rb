class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :omniauthable, :confirmable, omniauth_providers: [:google_oauth2]

  validates :username, presence: true, uniqueness: true

  def self.from_omniauth(access_token)
    data = access_token.info
    base_username = data['email'].split('@').first
    final_username = if User.exists?(username: base_username)
      "user-#{SecureRandom.uuid}"
    else
      base_username
    end

    user = User.find_or_create_by(email: data['email']) do |u|
      u.username = final_username
      u.password = Devise.friendly_token[0, 20]
      u.skip_confirmation!
    end
  end
end
