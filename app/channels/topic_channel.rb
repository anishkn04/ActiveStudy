class TopicChannel < ApplicationCable::Channel
  def subscribed
    @topic = Topic.find(params[:topic_id])
    @study_group = @topic.study_group

    unless current_user.member_of?(@study_group)
      reject
      return
    end

    stream_from "topic_#{@topic.id}"
  end

  def unsubscribed
    stop_all_streams
  end

  def receive(data)
    return unless data['contnet'].present?

    message = @topic.messages.create!(
      user: current_user,
      content: data['content']
    )
  end
end
