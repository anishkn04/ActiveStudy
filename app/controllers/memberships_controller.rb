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
    @membership = @study_group.memberships.find(params[:id])

    if @membership.user == current_user
      @membership.destroy
      redirect_to study_groups_path, notice: "Successfully left the group!"
    elsif current_user.owner_or_admin_of?(@study_group)
      @membership.destroy
      redirect_to study_group_path(@study_group), notice: "Member removed."
    else
      redirect_to @study_group, alert: "You don't have permission to do that!"
    end
  end

  def set_study_group
    @study_group = StudyGroup.find(params[:study_group_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to dashboard_index_path, alert: "Study Group does not exist!"
  end
end
