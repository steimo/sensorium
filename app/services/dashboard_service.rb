# Service object to handle dashboard business logic
class DashboardService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  # Load senses with their associations
  def senses
    @senses ||= user.senses.includes(:extensions, :activities).limit(5)
  end

  # Calculate duration for each sense today
  def sense_durations
    @sense_durations ||= senses.each_with_object({}) do |sense, hash|
      hash[sense.id] = sense.total_duration_today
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

  # Get today's activities
  def activities
    @activities ||= user.activities.where(occurred_on: Date.today)
  end

  # Get user extensions with impacts
  def extensions
    @extensions ||= user.extensions.includes(:impacts)
  end

  private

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
