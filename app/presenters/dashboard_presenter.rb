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

  def activity_slots
    @activity_slots ||= begin
      grouped = activities.group_by(&:occurred_on)
      (start_date..end_date).map { |date| (grouped[date] || []).sum(&:duration) }
    end
  end

  def max_slot_duration
    @max_slot_duration ||= [ activity_slots.max || 0, 1 ].max
  end
end
