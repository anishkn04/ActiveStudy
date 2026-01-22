class Message < ApplicationRecord
  belongs_to :user
  belongs_to :topic

  validates :content, presence: true, length: { maximum: 5000 }

  scope :recent, -> { order(created_at: :asc) }
end
