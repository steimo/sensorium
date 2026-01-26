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

    # Handle refresh_card request for Turbo Frame
    if params[:refresh_card] && params[:sense_id]
      @sense = current_user.senses.find(params[:sense_id])
      @card = @presenter.sense_cards.find { |c| c.sense.id == @sense.id }
      render partial: "dashboard/partials/sense_card", locals: { card: @card }
    end
  end
end
