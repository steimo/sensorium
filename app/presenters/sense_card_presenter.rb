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
    (total_duration / 3600.0).round(1)
  end

  private

  def ratio
    impact_ratio
  end
end
