class MembershipsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_study_group

  def create
    if current_user.member_of?(@study_group)
      redirect_to @study_group, notice: "Already in the group!"
      return
    end

    @study_group.memberships.create!(user: current_user, role: :member)
    redirect_to @study_group, notice: "Successfully joined the group!"
  end

  def destroy
    if current_user.member_of?(@study_group)
      @study_group.memberships.destroy(Membership.find_by(user: current_user, role: :member))
      redirect_to study_groups_path, notice: "Successfully left the group!"
      return
    end
    redirect_to study_groups_path, notice: "You are not a member of this group!"
  end

  def set_study_group
    @study_group = StudyGroup.find(params[:id])
  end
end
