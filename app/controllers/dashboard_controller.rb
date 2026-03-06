class DashboardController < ApplicationController
  def index
    selected_date = parse_date(params[:date])
    service = DashboardService.new(current_user, date: selected_date)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      yearly_activity_dates: service.yearly_activity_dates,
      selected_date: selected_date
    )
  end

  def timeline
    year = params[:year].to_i
    year = Date.today.year if year.zero?
    selected_date = parse_date(params[:date])
    active_dates = current_user.activities
      .where(started_at: Date.new(year, 1, 1).beginning_of_day..Date.new(year, 12, 31).end_of_day)
      .pluck(:started_at).map(&:to_date).to_set
    render partial: "dashboard/partials/timeline_year",
           locals: { year:, today: Date.today, selected_date:, active_dates: }
  end

  private

  def parse_date(date_param)
    Date.parse(date_param.to_s)
  rescue ArgumentError, TypeError
    Date.today
  end
end
