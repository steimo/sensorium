# Service object to handle dashboard business logic
class DashboardService
  attr_reader :user, :period, :start_date, :end_date

  def initialize(user, period: 'today')
    @user = user
    @period = period
    calculate_date_range
  end

  # Load senses with their associations
  def senses
    @senses ||= user.senses.includes(:extensions, :activities).limit(5)
  end

  # Calculate duration for each sense in the selected period
  def sense_durations
    @sense_durations ||= senses.each_with_object({}) do |sense, hash|
      hash[sense.id] = sense.total_duration_for_period(start_date, end_date)
    end
  end

  # Calculate total duration across all senses
  def total_duration
    @total_duration ||= sense_durations.values.sum
  end

  # Calculate impact ratios (0-1 scale)
  def impact_ratios
    @impact_ratios ||= calculate_impact_ratios
  end

  # Get activities for the selected period
  def activities
    @activities ||= user.activities.where(occurred_on: start_date..end_date)
  end

  # Get user extensions with impacts
  def extensions
    @extensions ||= user.extensions.includes(:impacts)
  end

  private

  def calculate_date_range
    case period
    when 'week'
      @start_date = Date.today.beginning_of_week
      @end_date = Date.today.end_of_week
    when 'month'
      @start_date = Date.today.beginning_of_month
      @end_date = Date.today.end_of_month
    else # 'today' or default
      @start_date = Date.today
      @end_date = Date.today
    end
  end

  def calculate_impact_ratios
    ratios = {}
    
    if total_duration > 0
      senses.each do |sense|
        ratios[sense.id] = sense_durations[sense.id].to_f / total_duration
      end
    else
      # Default to equal distribution if no activities
      equal_ratio = 1.0 / [senses.size, 1].max
      senses.each do |sense|
        ratios[sense.id] = equal_ratio
      end
    end
    
    ratios
  end
end
