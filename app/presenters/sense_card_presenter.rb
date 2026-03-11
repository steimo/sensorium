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
    @sense_activities ||= begin
      impacting_extension_ids = extensions
        .select { |e| e.respond_to?(:impacts) && e.impacts.any? { |i| i.sense_id == sense.id } }
        .map(&:id)
        .to_set

      activities.select { |a|
        a.sense_id == sense.id || impacting_extension_ids.include?(a.extension_id)
      }
    end
  end

  def top_extensions
    @top_extensions ||= begin
      extension_durations = sense_activities.group_by(&:extension_id).transform_values { |acts| acts.sum { |a| a.duration.to_i } }
      extension_durations.sort_by { |_, duration| -duration }.take(3)
    end
  end

  def total_duration
    @total_duration ||= sense_activities.sum { |a| a.duration.to_i }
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
