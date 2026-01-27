class ActivitySummary < ApplicationRecord
  belongs_to :user

  validates :period_start, :period_end, presence: true

  scope :unread, -> { where(read: false) }
  scope :recent, -> { order(created_at: :desc) }


  def read?
    read
  end

  def mark_as_read!
    update!(read: true)
  end

  def total_activity
    summary_data["total_activity"] || 0
  end

  def groups_summary
    summary_data["groups_summary"] || []
  end
end
