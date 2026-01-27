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
    @total_messages ||= base_messages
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
    @user.study_groups.map do |group|
      {
        "id" => group.id,
        "name" => group.name,
        "new_messages" => group.messages.where(created_at: @period_start..@period_end).count,
        "new_topics" => group.topics.where(created_at: @period_start..@period_end).count
      }
    end
  end

  def top_contributors
    contributors = base_messages
                     .group(:user_id)
                     .order("COUNT(*) DESC")
                     .limit(5)
                     .count

    users = User.where(id: contributors.keys).index_by(&:id)

    contributors.map do |user_id, count|
      {
        "user_id" => user_id,
        "name" => users[user_id]&.name,
        "count" => count
      }
    end
  end
end
