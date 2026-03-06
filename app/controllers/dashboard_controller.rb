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

  private

  def parse_date(date_param)
    Date.parse(date_param.to_s)
  rescue ArgumentError, TypeError
    Date.today
  end
end
