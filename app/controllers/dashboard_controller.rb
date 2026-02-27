class DashboardController < ApplicationController
  def index
    @period = params[:period].presence || "today"
    @date = parse_date(params[:date])
    service = DashboardService.new(current_user, period: @period, date: @date)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      period: service.period,
      start_date: service.start_date,
      end_date: service.end_date
    )
  end

  private

  def parse_date(date_param)
    Date.iso8601(date_param.to_s)
  rescue Date::Error
    Date.today
  end
end
