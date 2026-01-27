class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :omniauthable, :confirmable, omniauth_providers: [ :google_oauth2 ]

  has_many :memberships, dependent: :destroy
  has_many :study_groups, through: :memberships
  has_many :owned_groups, class_name: "StudyGroup", foreign_key: "owner_id", dependent: :destroy
  has_many :messages, dependent: :destroy
  has_many :topics, class_name: "Topic", foreign_key: "created_by_id", dependent: :destroy
  has_many :activity_summaries, dependent: :destroy

  validates :username, presence: true, uniqueness: true

  def member_of?(study_group)
    memberships.exists?(study_group: study_group)
  end

  def owner_or_admin_of?(study_group)
    study_group.owner_id == id ||
      study_group.memberships.exists?(user_id: id, role: "admin")
  end


  def role_in(study_group)
    memberships.find_by(study_group: study_group)&.role
  end

  def self.from_omniauth(access_token)
    data = access_token.info
    base_username = data["email"].split("@").first
    final_username = if User.exists?(username: base_username)
      "user-#{SecureRandom.uuid}"
    else
      base_username
    end

    user = User.find_or_create_by(email: data["email"]) do |u|
      u.username = final_username
      u.password = Devise.friendly_token[0, 20]
      u.skip_confirmation!
    end
  end
end
