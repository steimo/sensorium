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
    @recent_activities ||= activities.sort_by(&:occurred_on).reverse.take(5)
  end

  def activity_buckets
    case period
    when "today"
      hours = Array.new(24, 0)
      activities.each { |a| hours[a.created_at.hour] += a.duration if a.created_at }
      hours.each_with_index.map { |d, i| { value: (d / 60.0).round(1), label: i.to_s } }
    when "week"
      (start_date..end_date).map do |day|
        total = activities.select { |a| a.occurred_on == day }.sum(&:duration)
        { value: (total / 60.0).round(1), label: day.strftime("%a") }
      end
    when "month"
      (start_date..end_date).map do |day|
        total = activities.select { |a| a.occurred_on == day }.sum(&:duration)
        { value: (total / 60.0).round(1), label: day.day.to_s }
      end
    else
      []
    end
  end

  def max_bucket_value
    values = activity_buckets.map { |b| b[:value] }
    values.max.to_f > 0 ? values.max.to_f : 1.0
  end
end
