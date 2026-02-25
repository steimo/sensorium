class DashboardPresenter
  attr_reader :senses, :impact_ratios, :activities, :extensions, :period, :start_date, :end_date

  def initialize(senses:, impact_ratios:, activities:, extensions:, period: "today", start_date: nil, end_date: nil)
    @senses = senses
    @impact_ratios = impact_ratios
    @activities = activities
    @extensions = extensions
    @period = period
    @start_date = start_date
    @end_date = end_date
  end

  def grid_classes
    case senses.size
    when 1 then "grid-cols-1"
    when 2 then "grid-cols-1 md:grid-cols-2"
    when 3 then "grid-cols-1 md:grid-cols-3"
    when 4 then "grid-cols-1 md:grid-cols-2 lg:grid-cols-4"
    when 5 then "grid-cols-1 md:grid-cols-3 lg:grid-cols-5"
    when 6 then "grid-cols-1 md:grid-cols-3 lg:grid-cols-6"
    when 7..8 then "grid-cols-1 md:grid-cols-4 lg:grid-cols-#{senses.size}"
    else "grid-cols-1 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-#{[ senses.size, 6 ].min}"
    end
  end

  def sense_cards
    @sense_cards ||= senses.each_with_index.map do |sense, index|
      SenseCardPresenter.new(
        sense: sense,
        index: index,
        total_senses: senses.size,
        impact_ratio: impact_ratios[sense.id] || (1.0 / senses.size),
        activities: activities,
        extensions: extensions,
        period: period,
        start_date: start_date,
        end_date: end_date
      )
    end
  end

  def recent_activities
    @recent_activities ||= activities.sort_by { |a| [ a.occurred_on, a.id ] }.reverse.take(5)
  end

  def total_duration
    activities.sum(&:duration)
  end

  def duration_buckets
    case period
    when "today"
      sense_map_per_slot = Array.new(24) { Hash.new(0) }
      activities.each do |a|
        next unless a.created_at
        sense_map_per_slot[a.created_at.hour][a.sense_id] += a.duration
      end
      sense_map_per_slot.each_with_index.map { |sm, i| build_bucket(label: i.to_s, sense_map: sm) }
    when "week"
      (start_date..end_date).map do |day|
        sense_map = Hash.new(0)
        activities.select { |a| a.occurred_on == day }.each { |a| sense_map[a.sense_id] += a.duration }
        build_bucket(label: day.strftime("%a"), sense_map: sense_map)
      end
    when "month"
      (start_date..end_date).map do |day|
        sense_map = Hash.new(0)
        activities.select { |a| a.occurred_on == day }.each { |a| sense_map[a.sense_id] += a.duration }
        build_bucket(label: day.day.to_s, sense_map: sense_map)
      end
    else
      []
    end
  end

  def max_bucket_value
    values = duration_buckets.map { |b| b[:total] }
    values.max.to_f > 0 ? values.max.to_f : 1.0
  end

  private

  def build_bucket(label:, sense_map:)
    sense_values = sense_map.map do |sense_id, duration|
      sense = senses.find { |s| s.id == sense_id }
      { sense_id: sense_id, color: sense&.color || "#cccccc", value: (duration / 60.0).round(1) }
    end
    total = sense_values.sum { |sv| sv[:value] }
    { label: label, total: total.round(1), sense_values: sense_values }
  end
end
