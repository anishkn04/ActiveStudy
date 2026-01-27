class Topic < ApplicationRecord
  belongs_to :study_group
  belongs_to :created_by, class_name: "User"
  has_many :messages, dependent: :destroy
  has_many_attached :files

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }

  scope :ordered, -> { order(:position, :created_at) }
end
