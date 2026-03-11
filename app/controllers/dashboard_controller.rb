class DashboardController < ApplicationController
  def index
    selected_date = parse_date(params[:date])
    service = DashboardService.new(current_user, date: selected_date)

    media_env = MediaEnvironmentService.new(
      activities: service.activities,
      extensions: service.extensions
    )

    @presenter = DashboardPresenter.new(
      senses: service.senses,
      impact_ratios: service.impact_ratios,
      activities: service.activities,
      extensions: service.extensions,
      selected_date: selected_date,
      media_environment: media_env
    )
  end

  private

  def parse_date(date_param)
    Date.parse(date_param.to_s)
  rescue ArgumentError, TypeError
    Date.today
  end
end
