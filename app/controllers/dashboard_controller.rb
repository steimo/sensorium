class DashboardController < ApplicationController
  def index
    service = DashboardService.new(current_user)

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      timeline_data: service.timeline_data
    )
  end
end
