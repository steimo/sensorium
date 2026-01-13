class DashboardController < ApplicationController

  # app/controllers/dashboard_controller.rb
  def index
    @senses = current_user.senses.includes(:extensions, :activities)
    # Get the highest duration of any sense today to use as a baseline
    @max_duration = @senses.map { |s| s.activities.where(occurred_on: Date.today).sum(:duration) }.max || 1
  end
end