class StudyGroupsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_study_group, only: [ :show, :edit, :update, :destroy ]

  def index
    @study_groups = StudyGroup.public_groups.or(
      StudyGroup.where(id: current_user.study_groups.select(:id))
    ).distinct.order(created_at: :desc)
  end

  def show
    @topics = @study_group.topics.ordered
  end

  def new
    @study_group = StudyGroup.new
  end

  def create
    @study_group = current_user.owned_groups.build(study_group_params)

    if @study_group.save
      redirect_to @study_group, notice: 'Study group created successfully!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @study_group.update(study_group_params)
      redirect_to @study_group, notice: "Study group updated!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @study_group.destroy
    redirect_to study_groups_path, notice: "Study group deleted!"
  end

  private

  def set_study_group
    @study_group = StudyGroup.find(params[:id])
  end

  def study_group_params
    params.expect(study_group: [ :name, :description, :is_public ])
  end
end
