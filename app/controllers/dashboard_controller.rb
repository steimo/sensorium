class DashboardController < ApplicationController

  def index
    period = params[:period] || 'today'
    service = DashboardService.new(current_user, period: period)
    
    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions
    )
    
    # Keep instance variables for backward compatibility with the view
    @senses = service.senses
    @impact_ratios = service.impact_ratios
    @activities = service.activities
    @extensions = service.extensions
  end
end