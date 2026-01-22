class StudyGroup < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :memberships, dependent: :destroy
  has_many :members, through: :memberships, source: :user
  has_many :topics, dependent: :destroy

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :invite_code, presence: true, uniqueness: true

  before_validation :generate_unique_invite_code, on: :create
  after_create :add_owner_as_admin

  scope :public_groups, -> { where(is_public: true) }

  private

  def generate_unique_invite_code
    return if invite_code.present?

    self.invite_code = loop do
      code = SecureRandom.alphanumeric(10).upcase
      break code unless self.class.exists?(invite_code: code)
    end
  end

  def add_owner_as_admin
    memberships.create!(user: owner, role: :admin)
  end
end
