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
    case period
    when "today"
      # Activities only have date precision; fill segments proportional to total tracked duration
      total_secs = activities.sum(&:duration).to_i
      active_count = [ (total_secs.to_f / 3600).ceil, 24 ].min
      (0..23).map { |h| { label: format("%02d", h), active: h < active_count } }
    when "week"
      active_dates = activities.map(&:occurred_on).to_set
      day_names = %w[Mon Tue Wed Thu Fri Sat Sun]
      (0..6).map do |i|
        date = start_date + i
        wday = date.wday == 0 ? 6 : date.wday - 1
        { label: day_names[wday], active: active_dates.include?(date) }
      end
    when "month"
      active_dates = activities.map(&:occurred_on).to_set
      (start_date..end_date).map { |date| { label: date.day.to_s, active: active_dates.include?(date) } }
    else
      []
    end
  end

  def timeline_label_step
    case period
    when "today"  then 6  # labels at 00, 06, 12, 18 across 24 segments
    when "month"  then 7  # labels at 1, 8, 15, 22 across 28–31 segments
    else               1  # all labels visible (7 segments for week)
    end
  end
end
