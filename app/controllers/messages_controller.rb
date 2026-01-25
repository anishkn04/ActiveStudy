class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_member!

  private

  def set_topic
    @study_group = StudyGroup.find(params[:study_group_id])
    @topic = @study_group.topics.find(params[:topic_id])
  end

  def message_params
    params.expect(message: [ :content ])
  end

  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_groups_path, notice: "Access denied!"
    end
  end
end
