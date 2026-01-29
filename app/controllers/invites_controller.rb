class InvitesController < ApplicationController
  before_action :authenticate_user!

  def show
    @study_group = StudyGroup.find_by!(invite_code: params[:code])

    unless current_user.member_of?(@study_group)
      @study_group.memberships.create!(user: current_user, role: :member)
    end
    redirect_to @study_group, notice: "Successfully joined the group!"
  rescue ActiveRecord::RecordNotFound
    redirect_to study_groups_path, alert: "Invalid invite code"
  end
end
