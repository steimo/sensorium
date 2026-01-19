class DashboardController < ApplicationController

  def index
    @senses = current_user.senses.includes(:extensions, :activities).limit(5)

    # Calculate today's activity duration for each sense
    @sense_durations = {}
    @senses.each do |sense|
      @sense_durations[sense.id] = sense.total_duration_today
    end

    # Calculate total duration across all senses
    @total_duration = @sense_durations.values.sum

    # Calculate impact ratios (0-1 scale)
    @impact_ratios = {}
    if @total_duration > 0
      @senses.each do |sense|
        @impact_ratios[sense.id] = @sense_durations[sense.id].to_f / @total_duration
      end
    else
      # Default to equal distribution if no activities
      equal_ratio = 1.0 / [@senses.size, 1].max
      @senses.each do |sense|
        @impact_ratios[sense.id] = equal_ratio
      end
    end
    # In your controller action
    @activities = current_user.activities.where(occurred_on: DateTime.now)
    @extensions = current_user.extensions.includes(:impacts)
    @trends = {} # Optional: calculate trend comparison
  end
end