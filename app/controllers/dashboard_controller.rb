class DashboardController < ApplicationController
  def index
    @view = params[:view] || "today"
    @date = params[:date] ? Date.parse(params[:date]) : Date.today
    service = DashboardService.new(current_user, view: @view, date: @date)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      view: service.view,
      date: service.date,
      start_date: service.start_date,
      end_date: service.end_date
    )
  end
end
