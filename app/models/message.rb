class Message < ApplicationRecord
  belongs_to :user
  belongs_to :topic
  has_many_attached :files

  validates :content, length: { maximum: 5000 }, allow_blank: true
  validate :content_or_files_present

  scope :recent, -> { order(created_at: :asc) }

  after_create_commit :broadcast_to_topic

  private

  def content_or_files_present
    if content.blank? && !files.attached?
      errors.add(:base, "Message must have either content or files")
    end
  end

  def broadcast_to_topic
    broadcast_append_to "topic#{topic_id}",
                        target: "messages",
                        partial: "messages/message",
                        locals: { message: self }
  end
end
