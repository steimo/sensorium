# Presenter to handle dashboard presentation logic
class DashboardPresenter
  attr_reader :senses, :impact_ratios, :activities, :extensions

  def initialize(senses:, impact_ratios:, activities:, extensions:)
    @senses = senses
    @impact_ratios = impact_ratios
    @activities = activities
    @extensions = extensions
  end

  # Calculate grid classes based on number of senses
  def grid_classes
    case senses.size
    when 1 then "grid-cols-1"
    when 2 then "grid-cols-1 md:grid-cols-2"
    when 3 then "grid-cols-1 md:grid-cols-3"
    when 4 then "grid-cols-1 md:grid-cols-2 lg:grid-cols-4"
    when 5 then "grid-cols-1 md:grid-cols-3 lg:grid-cols-5"
    when 6 then "grid-cols-1 md:grid-cols-3 lg:grid-cols-6"
    when 7..8 then "grid-cols-1 md:grid-cols-4 lg:grid-cols-#{senses.size}"
    else "grid-cols-1 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-#{[senses.size, 6].min}"
    end
  end

  # Prepare data for each sense card
  def sense_cards
    @sense_cards ||= senses.each_with_index.map do |sense, index|
      SenseCardPresenter.new(
        sense: sense,
        index: index,
        total_senses: senses.size,
        impact_ratio: impact_ratios[sense.id] || (1.0 / senses.size),
        activities: activities,
        extensions: extensions
      )
    end
  end

  # Get recent activities sorted and limited
  def recent_activities
    @recent_activities ||= activities.sort_by(&:occurred_on).reverse.take(5)
  end
end
