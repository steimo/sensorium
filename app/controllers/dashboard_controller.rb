class DashboardController < ApplicationController
  def index
    @period = params[:period] || "today"
    @date = params[:date].present? ? (Date.parse(params[:date]) rescue Date.today) : Date.today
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
end
