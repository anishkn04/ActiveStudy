class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :omniauthable, :confirmable, omniauth_providers: [:google_oauth2]

  validates :username, presence: true, uniqueness: true


  def self.from_omniauth(access_token)
    data = access_token.info

    user = User.find_or_create_by(email: data['email']) do |u|
      u.username = data['email'].split('@').first
      u.password = Devise.friendly_token[0,20]
    end
  end
end
