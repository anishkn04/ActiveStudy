class TopicsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_study_group
  before_action :authorize_member!, only: [ :show ]
  before_action :authorize_owner_or_admin!, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_topic, only: [ :show, :edit, :update, :destroy ]

  def show
    @messages = @topic.messages.includes(:user).recent.last(50)

    if turbo_frame_request_id == "files_or_desc_frame"
      render partial: "description", locals: { topic: @topic }
    end
  end

  def new
    @topic = @study_group.topics.build
  end

  def create
    @topic = @study_group.topics.build(topic_params)
    @topic.files.attach(params[:files])
    @topic.created_by = current_user

    if @topic.save
      redirect_to study_group_topic_path(@study_group, @topic), notice: "Topic created!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @topic.update(topic_params)
      redirect_to study_group_topic_path(@study_group, @topic), notice: "Topic updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @topic.destroy
    redirect_to @study_group, notice: "Topic deleted."
  end

  private

  def set_study_group
    @study_group = StudyGroup.find(params[:study_group_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to dashboard_index_path, alert: "Study Group does not exist!"
  end

  def set_topic
    @topic = @study_group.topics.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    if @study_group
      redirect_to @study_group, alert: "Topic does not exist!"
    else
      redirect_to dashboard_index_path, alert: "Study Group does not exist!"
    end

  end

  def topic_params
    params.expect(topic: [ :title, :description, files: [] ])
  end

  def authorize_member!
    unless current_user.member_of?(@study_group)
      redirect_to study_group_path(@study_group), alert: "Members only"
    end
  end

  def authorize_owner_or_admin!
    unless @study_group.owner == current_user || current_user.role_in(@study_group) == "admin"
      redirect_to @study_group, alert: "Only owners and admins can manage topics"
    end
  end
end
