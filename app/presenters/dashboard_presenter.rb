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

  def timeline_segments
    @timeline_segments ||= case period
    when "week"  then build_weekday_segments
    when "month" then build_month_day_segments
    else              build_hour_segments
    end
  end

  private

  def build_hour_segments
    totals = Array.new(24, 0)
    activities.each { |a| totals[a.created_at.in_time_zone.hour] += a.duration }
    max = 3600.0
    (0..23).map do |h|
      duration = totals[h]
      fill = [ duration / max, 1.0 ].min
      { label: h.to_s, duration: duration, fill: fill, opacity: fill > 0 ? (0.15 + fill * 0.85).round(2) : 0.1 }
    end
  end

  def build_weekday_segments
    week_start = start_date.beginning_of_week
    days = (0..6).map { |i| week_start + i.days }
    totals = days.each_with_object({}) { |d, h| h[d] = 0 }
    activities.each { |a| totals[a.occurred_on] += a.duration if totals.key?(a.occurred_on) }
    max = [ totals.values.max.to_f, 1.0 ].max
    days.map do |d|
      fill = totals[d] / max
      { label: d.strftime("%a"), duration: totals[d], fill: fill, opacity: fill > 0 ? (0.15 + fill * 0.85).round(2) : 0.1 }
    end
  end

  def build_month_day_segments
    days = (start_date..end_date).to_a
    totals = days.each_with_object({}) { |d, h| h[d] = 0 }
    activities.each { |a| totals[a.occurred_on] += a.duration if totals.key?(a.occurred_on) }
    max = [ totals.values.max.to_f, 1.0 ].max
    days.map do |d|
      fill = totals[d] / max
      { label: d.day.to_s, duration: totals[d], fill: fill, opacity: fill > 0 ? (0.15 + fill * 0.85).round(2) : 0.1 }
    end
  end
end
