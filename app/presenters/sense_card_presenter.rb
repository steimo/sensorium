# Presenter to handle individual sense card presentation logic
class SenseCardPresenter
  attr_reader :sense, :index, :total_senses, :impact_ratio, :activities, :extensions

  def initialize(sense:, index:, total_senses:, impact_ratio:, activities:, extensions:)
    @sense = sense
    @index = index
    @total_senses = total_senses
    @impact_ratio = impact_ratio
    @activities = activities
    @extensions = extensions
  end

  # Calculate opacity based on impact ratio
  def opacity
    [impact_ratio * total_senses, 0.3].max * 0.1
  end

  # Calculate overflow amount
  def overflow_amount
    ratio > (1.0 / total_senses) ? (ratio - (1.0 / total_senses)) * 100 : 0
  end

  # Calculate overflow size
  def overflow_size
    [overflow_amount * 3, 50].min
  end

  # Check if sense has overflow
  def has_overflow?
    overflow_amount > 0
  end

  # Check if this is the first sense
  def first?
    index == 0
  end

  # Check if this is the last sense
  def last?
    index == total_senses - 1
  end

  # Get activities for this sense
  def sense_activities
    @sense_activities ||= activities.select { |a| a.sense_id == sense.id }
  end

  # Get top extensions for this sense
  def top_extensions
    @top_extensions ||= begin
      extension_durations = sense_activities.group_by(&:extension_id).transform_values { |acts| acts.sum(&:duration) }
      extension_durations.sort_by { |_, duration| -duration }.take(3)
    end
  end

  # Total duration for this sense
  def total_duration
    @total_duration ||= sense_activities.sum(&:duration)
  end

  # Ratio as a percentage
  def ratio_percentage
    (ratio * 100).round
  end

  # Duration in hours
  def duration_hours
    (total_duration / 60.0).round(1)
  end

  # Progress bar width
  def progress_width
    [ratio * 100 * total_senses, 100].min
  end

  private

  def ratio
    impact_ratio
  end
end
