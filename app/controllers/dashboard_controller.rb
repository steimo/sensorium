class DashboardController < ApplicationController
  def index
    @period = params[:period] || "today"
    @date = begin
      params[:date].present? ? Date.parse(params[:date]) : Date.today
    rescue ArgumentError, TypeError
      Date.today
    end
    service = DashboardService.new(current_user, period: @period, date: @date)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      period: service.period,
      start_date: service.start_date,
      end_date: service.end_date,
      anchor_date: @date
    )
  end
end
