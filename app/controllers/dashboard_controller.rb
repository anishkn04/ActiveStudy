class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @joined_study_groups = current_user.study_groups.includes(:owner).distinct.order(created_at: :desc)
  end
end
