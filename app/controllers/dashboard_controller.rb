class DashboardController < ApplicationController
  def index
    selected_date = parse_date(params[:date])
    service = DashboardService.new(current_user, date: selected_date)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      selected_date: selected_date
    )
  end

  def timeline
    year = params[:year].to_i
    year = Date.today.year if year.zero?
    selected_date = parse_date(params[:date])
    active_dates = current_user.activities.active_dates_for_year(year)
    render json: {
      year: year,
      today: Date.today.iso8601,
      selected_date: selected_date.iso8601,
      active_dates: active_dates.map(&:iso8601)
    }
  end

  private

  def parse_date(date_param)
    Date.parse(date_param.to_s)
  rescue ArgumentError, TypeError
    Date.today
  end
end
