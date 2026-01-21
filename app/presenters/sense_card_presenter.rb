class SenseCardPresenter
  attr_reader :sense, :index, :total_senses, :impact_ratio, :activities, :extensions, :period, :start_date, :end_date

  def initialize(sense:, index:, total_senses:, impact_ratio:, activities:, extensions:, period: "today", start_date: nil, end_date: nil)
    @sense = sense
    @index = index
    @total_senses = total_senses
    @impact_ratio = impact_ratio
    @activities = activities
    @extensions = extensions
    @period = period
    @start_date = start_date
    @end_date = end_date
  end

  def opacity
    [ impact_ratio * total_senses, 0.3 ].max * 0.1
  end

  def overflow_amount
    ratio > (1.0 / total_senses) ? (ratio - (1.0 / total_senses)) * 100 : 0
  end

  def overflow_size
    [ overflow_amount * 3, 50 ].min
  end

  def has_overflow?
    overflow_amount > 0
  end

  def first?
    index == 0
  end

  def last?
    index == total_senses - 1
  end

  def sense_activities
    @sense_activities ||= activities.select { |a| a.sense_id == sense.id }
  end

  def top_extensions
    @top_extensions ||= begin
      extension_durations = sense_activities.group_by(&:extension_id).transform_values { |acts| acts.sum(&:duration) }
      extension_durations.sort_by { |_, duration| -duration }.take(3)
    end
  end

  def total_duration
    @total_duration ||= sense_activities.sum(&:duration)
  end

  def ratio_percentage
    (ratio * 100).round
  end

  def duration_hours
    (total_duration / 60.0).round(1)
  end

  # Activity frequency indicator - replaces progress_width
  # Shows different metrics based on the selected time period
  def activity_frequency_progress
    case period
    when "today"
      # Progress toward daily goal (default 30 minutes)
      current_minutes = total_duration / 60.0
      [(current_minutes / daily_goal_minutes * 100).round, 100].min
    when "week"
      # Days with activities this week
      unique_days = sense_activities.map(&:occurred_on).uniq.count
      total_days = 7
      (unique_days / total_days.to_f * 100).round
    when "month"
      # Days with activities this month
      unique_days = sense_activities.map(&:occurred_on).uniq.count
      total_days = days_in_period
      return 0 if total_days.zero?
      (unique_days / total_days.to_f * 100).round
    else
      # Default fallback for unknown periods
      0
    end
  end

  def activity_frequency_label
    case period
    when "today"
      current_minutes = (total_duration / 60.0).round
      "#{current_minutes}/#{daily_goal_minutes} min"
    when "week"
      unique_days = sense_activities.map(&:occurred_on).uniq.count
      "#{unique_days}/7 days active"
    when "month"
      unique_days = sense_activities.map(&:occurred_on).uniq.count
      total_days = days_in_period
      "#{unique_days}/#{total_days} days"
    else
      # Default fallback for unknown periods
      "No data"
    end
  end

  private

  def ratio
    impact_ratio
  end

  # Daily goal in minutes - TODO: Make this user-configurable in the future
  # 120 minutes (2 hours) represents a fair share of ~10 productive waking hours
  # distributed across all senses (assuming 5 senses: 600 min ÷ 5 = 120 min/sense)
  def daily_goal_minutes
    120
  end

  def days_in_period
    return 1 unless start_date && end_date # Return 1 to avoid division by zero
    (end_date - start_date).to_i + 1
  end
end
