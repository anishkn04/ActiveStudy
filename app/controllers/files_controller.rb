class FilesController < ApplicationController
  before_action :set_study_group_and_topic, only: [:index]
  before_action :set_study_group_only, only: [:study_group_files]
  before_action :authorize_member!

  def index
    @messages_with_files = @topic.messages
                                 .includes(:user, files_attachments: :blob)
                                 .where.not(active_storage_attachments: { id: nil })
                                 .recent
  end

  def study_group_files
    topics_with_topic_files = @study_group.topics.includes(files_attachments: :blob).where.not(active_storage_attachments: { id: nil })

    @messages_with_files = Message.joins(:topic)
                                  .where(topics: { study_group_id: @study_group.id })
                                  .includes(:user, :topic, files_attachments: :blob)
                                  .where.not(active_storage_attachments: { id: nil })
                                  .recent

    @all_files = []
    topics_with_topic_files.each do |topic|
      topic.files.each { |file| @all_files << file }
    end
    @messages_with_files.each do |message|
      message.files.each { |file| @all_files << file }
    end
  end

  private

  def set_study_group_and_topic
    @study_group = StudyGroup.find(params[:study_group_id])
    @topic = Topic.find(params[:topic_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to dashboard_index_path, alert: "Study Group or topic does not exist anymore!"
  end

  def set_study_group_only
    @study_group = StudyGroup.find(params[:study_group_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to dashboard_index_path, alert: "Study Group does not exist anymore!"
  end

  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_group_path(@study_group), alert: "Members only"
    end
  end
end
