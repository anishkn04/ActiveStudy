class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    joined_group_ids = current_user.memberships.distinct.map do |membership|
      membership.study_group_id
    end
    @joined_study_groups = StudyGroup.find(joined_group_ids)
  end
end
