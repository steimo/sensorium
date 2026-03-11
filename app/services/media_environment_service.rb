class MediaEnvironmentService
  attr_reader :activities, :extensions

  def initialize(activities:, extensions:)
    @activities = activities
    @extensions = extensions
  end

  def temperature_balance
    @temperature_balance ||= calculate_temperature_balance
  end

  def dominant_temperature
    return nil if temperature_balance[:hot_duration].zero? && temperature_balance[:cool_duration].zero?

    temperature_balance[:hot_duration] >= temperature_balance[:cool_duration] ? "hot" : "cool"
  end

  def hot_percentage
    total = classified_duration
    return 0 if total.zero?

    (temperature_balance[:hot_duration].to_f / total * 100).round
  end

  def cool_percentage
    total = classified_duration
    return 0 if total.zero?

    (temperature_balance[:cool_duration].to_f / total * 100).round
  end

  def environment_message
    return nil if activities.empty?

    if classified_duration.zero?
      "Classify your extensions as hot or cool to see media environment insights."
    elsif dominant_temperature == "hot"
      if hot_percentage >= 80
        "Your media environment is intensely hot — high-definition, specialist media dominate. Consider balancing with cooler, more participatory media."
      else
        "Your media environment leans hot — you're engaging more with high-definition, specialist media than participatory ones."
      end
    else
      if cool_percentage >= 80
        "Your media environment is deeply cool — participatory, low-definition media dominate. You're actively completing the message."
      else
        "Your media environment leans cool — you're engaging more with participatory media that invite involvement."
      end
    end
  end

  def sense_ratio_insight
    return nil if activities.empty?

    sense_durations = activities.group_by(&:sense_id).transform_values { |acts| acts.sum { |a| a.duration.to_i } }
    return nil if sense_durations.empty?

    total = sense_durations.values.sum
    return nil if total.zero?

    max_sense_id, max_duration = sense_durations.max_by { |_, d| d }
    max_ratio = max_duration.to_f / total

    if max_ratio >= 0.6
      sense = find_sense(max_sense_id)
      return nil unless sense

      "Your #{sense.name} sense dominates at #{(max_ratio * 100).round}% — McLuhan warned that overextension of one sense numbs the others."
    end
  end

  def tetrad_coverage
    classified = extensions.select(&:tetrad_started?)
    complete = extensions.select(&:tetrad_complete?)
    { started: classified.size, complete: complete.size, total: extensions.size }
  end

  def has_insights?
    environment_message.present? || sense_ratio_insight.present?
  end

  private

  def calculate_temperature_balance
    hot_duration = 0
    cool_duration = 0

    extension_index = extensions.index_by(&:id)

    activities.each do |activity|
      ext = extension_index[activity.extension_id]
      next unless ext

      duration = activity.duration.to_i
      case ext.temperature
      when "hot"
        hot_duration += duration
      when "cool"
        cool_duration += duration
      end
    end

    { hot_duration: hot_duration, cool_duration: cool_duration }
  end

  def classified_duration
    @classified_duration ||= temperature_balance[:hot_duration] + temperature_balance[:cool_duration]
  end

  def find_sense(sense_id)
    # Use the activity's sense association to find the sense
    activity = activities.find { |a| a.sense_id == sense_id }
    activity&.sense
  end
end
