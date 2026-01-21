class DashboardController < ApplicationController
  def index
    @period = params[:period] || "today"
    service = DashboardService.new(current_user, period: @period)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      period: service.period,
      start_date: service.start_date,
      end_date: service.end_date
    )

    @senses = service.senses
    @impact_ratios = service.impact_ratios
    @activities = service.activities
    @extensions = service.extensions
  end
end
