class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :study_group

  enum :role, { member: 0, moderator: 1, admin: 2 }

  validates :user_id, uniqueness: { scope: :study_group_id }
end
