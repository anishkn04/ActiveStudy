class FilesController < ApplicationController
  before_action :set_study_group_and_topic
  before_action :authorize_member!

  def index
    # @topic is already set by the before_action
  end

  def set_study_group_and_topic
    @study_group = StudyGroup.find(params[:study_group_id])
    @topic = Topic.find(params[:topic_id])
  end
  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_group_path(@study_group), alert: 'Members only'
    end
  end
end
