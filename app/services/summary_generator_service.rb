class SummaryGeneratorService
  def initialize(user, period_start, period_end)
    @user = user
    @period_start = period_start
    @period_end = period_end
  end

  def generate
    {
      "total_activity" => total_messages + new_topics_count,
      "message_count" => total_messages,
      "new_topics" => new_topics_count,
      "new_members" => new_members_count,
      "group_summary" => groups_summary,
      "top_contributers" => top_contributors
    }
  end

  private

  def base_messages
    Message.joins(topic: { study_group: :memberships })
           .where(memberships: { user_id: @user.id })
           .where(messages: { created_at: @period_start..@period_end })
  end

  def total_messages
    @total_messages ||= base_messages.count
  end

  def new_topics_count
    @new_topics_count ||= Topic.joins(study_group: :memberships)
                               .where(memberships: { user_id: @user.id })
                               .where(created_at: @period_start..@period_end)
                               .count
  end

  def new_members_count
    @new_members_count ||= Membership
                             .where(study_group: @user.study_groups)
                             .where(created_at: @period_start..@period_end)
                             .count
  end

  def groups_summary
    message_counts = Message.joins(:topic)
                            .where(topics: { study_group_id: @user.study_groups.pluck(:id) })
                            .where(created_at: @period_start..@period_end)
                            .group("topics.study_group_id")
                            .count

    topic_counts = Topic.where(study_group_id: @user.study_groups.pluck(:id))
                        .where(created_at: @period_start..@period_end)
                        .group(:study_group_id)
                        .count
    @user.study_groups.map do |group|
      {
        "id" => group.id,
        "name" => group.name,
        "new_messages" => message_counts[group.id] || 0,
        "new_topics" => topic_counts[group.id] || 0
      }
    end
  end

  def top_contributors
    contributors = base_messages
                     .group(:user_id)
                     .count
                     .sort_by { |_user_id, count| -count }
                     .take(5)
                     .to_h

    users = User.where(id: contributors.keys).index_by(&:id)

    contributors.map do |user_id, count|
      {
        "user_id" => user_id,
        "name" => users[user_id]&.username,
        "count" => count
      }
    end
  end
end
