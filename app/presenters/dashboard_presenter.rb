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
    when "week"  then date_segments(start_date..end_date, format: :short_day)
    when "month" then date_segments(start_date..end_date, format: :day_number)
    else              hour_segments
    end
  end

  private

  def hour_segments
    total_seconds = activities.sum { |a| a.duration }.clamp(0, 86400)
    (0..23).map do |hour|
      hour_start   = hour * 3600
      hour_filled  = [ total_seconds - hour_start, 3600 ].min.clamp(0, 3600)
      {
        label: "#{hour}h",
        fill_percentage: (hour_filled / 3600.0 * 100).round,
        show_label: (hour % 6).zero?
      }
    end
  end

  def date_segments(range, format:)
    by_date = activities.group_by(&:occurred_on)
    range.map do |date|
      day_total = (by_date[date] || []).sum { |a| a.duration }
      label     = format == :short_day ? date.strftime("%a") : date.day.to_s
      show_label = format == :short_day || (date.day % 7 == 1)
      {
        label: label,
        fill_percentage: (day_total / 86400.0 * 100).round.clamp(0, 100),
        show_label: show_label
      }
    end
  end
end
