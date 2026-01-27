class SummariesController < ApplicationController
  before_action :authenticate_user!

  def index
    @summaries = current_user.activity_summaries.recent.limit(10)
    @unread_count = current_user.activity_summaries.unread.count
  end

  def show
    @summary = current_user.activity_summaries.find(params[:id])
    @summary.mark_as_read!
  end
end
