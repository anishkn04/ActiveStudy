class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_topic
  before_action :authorize_member!

  def create
    @message = @topic.messages.build(message_params)
    @message.user = current_user

    if @message.save
      broadcast_message

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to study_group_topic_path(@study_group, @topic) }
      end
    else
      redirect_to study_group_topic_path(@study_group, @topic), alert: "Could not send message"
    end
  end

  private

  def set_topic
    @study_group = StudyGroup.find(params[:study_group_id])
    @topic = @study_group.topics.find(params[:topic_id])
  rescue ActiveRecord::RecordNotFound
    if @study_group
      redirect_to @study_group, alert: "Topic does not exist!"
    else
      redirect_to dashboard_index_path, alert: "Study group does not exist!"
    end
  end

  def message_params
    params.expect(message: [:content, files: []])
  end

  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_groups_path, notice: "Access denied!"
    end
  end

  def broadcast_message
    Turbo::StreamsChannel.broadcast_append_to(
      "topic_#{@topic.id}",
      target: "messages",
      partial: "messages/message",
      locals: { message: @message }
    )
  end
end
