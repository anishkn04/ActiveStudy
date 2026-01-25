class Message < ApplicationRecord
  belongs_to :user
  belongs_to :topic

  validates :content, presence: true, length: { maximum: 5000 }

  scope :recent, -> { order(created_at: :asc) }

  after_create_commit :broadcast_to_topic

  private

  def broadcast_to_topic
    broadcast_append_to "topic#{topic_id}",
                        target: "messages",
                        partial: "messages/message",
                        locals: { message: self }
  end
end
