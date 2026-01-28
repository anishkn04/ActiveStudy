class StudyGroupsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_study_group, only: [ :show, :edit, :update, :destroy ]

  def index
    @study_groups = StudyGroup.public_groups.where.not(id: current_user.study_groups.select(:id)).distinct.order(created_at: :desc)
  end

  def show
    authorize_member_or_public!
    @topics = @study_group.topics.ordered
    @is_a_member = current_user.member_of?(@study_group)
    @is_admin_or_owner = current_user.owner_or_admin_of?(@study_group)
  end

  def new
    @study_group = StudyGroup.new
  end

  def create
    @study_group = current_user.owned_groups.build(study_group_params)
    if @study_group.save
      redirect_to @study_group, notice: "Study group created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize_owner!
  end

  def update
    authorize_owner!
    if @study_group.update(study_group_params)
      redirect_to @study_group, notice: "Study group updated!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize_owner!
    @study_group.destroy
    redirect_to study_groups_path, notice: "Study group deleted!"
  end

  private

  def set_study_group
    @study_group = StudyGroup.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to study_groups_path, alert: "Study group does not exist!"
  end

  def study_group_params
    params.expect(study_group: [ :name, :description, :is_public ])
  end

  def authorize_member_or_public!
    unless @study_group.is_public || current_user.member_of?(@study_group)
      redirect_to study_groups_path, alert: "Access denied"
    end
  end

  def authorize_owner!
    unless @study_group.owner == current_user
      redirect_to @study_group, alert: "Only the owner can perform this action"
    end
  end
end
