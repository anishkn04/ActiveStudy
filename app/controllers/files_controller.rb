class FilesController < ApplicationController
  before_action :set_study_group_and_topic, only: [:index]
  before_action :set_study_group_only, only: [:study_group_files]
  before_action :authorize_member!

  def index
  end

  def study_group_files
    @topics_with_files = @study_group.topics.includes(files_attachments: :blob).where.not(active_storage_attachments: { id: nil })
  end

  private

  def set_study_group_and_topic
    @study_group = StudyGroup.find(params[:study_group_id])
    @topic = Topic.find(params[:topic_id])
  end

  def set_study_group_only
    @study_group = StudyGroup.find(params[:study_group_id])
  end

  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_group_path(@study_group), alert: 'Members only'
    end
  end
end
