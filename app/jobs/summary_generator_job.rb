class SummaryGeneratorJob < ApplicationJob
  queue_as :default

  def perform(period: :daily)
    period_start, period_end = calculate_period(period)

    User.find_each do |user|
      next if user.study_groups.empty?

      summary = SummaryGeneratorService
                  .new(user, period_start, period_end)
                  .generate

      next if summary["total_activity"].zero?

      ActivitySummary.create!(
        user: user,
        period_start: period_start,
        period_end: period_end,
        summary_data: summary
      )
    end
  end

  private

  def calculate_period(period)
    case period
    when :daily
      [ 1.day.ago.beginning_of_day, 1.day.ago.end_of_day ]
    when :weekly
      [ 1.week.ago.beginning_of_week, 1.week.ago.end_of_week ]
    else
      [ 1.day.ago.beginning_of_day, 1.day.ago.end_of_day ]
    end
  end
end
