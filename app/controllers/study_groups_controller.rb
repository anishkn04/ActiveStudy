class StudyGroupsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_study_group, only: [ :show, :edit, :update, :destroy ]

  def index
  end

  def show
  end

  def new
  end

  def create
  end

  def edit
  end

  def update
  end

  def destroy
  end

  private

  def set_study_group
    @study_group = StudyGroup.find(params[:id])
  end

  def study_group_params
    params.expect(study_group: [ :name, :description, :is_public ])
  end
end
