class DashboardService
  attr_reader :user, :period, :start_date, :end_date

  def initialize(user, period: "today")
    @user = user
    @period = period
    calculate_date_range
  end

  def senses
    @senses ||= user.senses.includes(:extensions, :activities).order(:created_at)
  end

  def sense_durations
    @sense_durations ||= senses.each_with_object({}) do |sense, hash|
      hash[sense.id] = sense.total_duration_for_period(start_date, end_date)
    end
  end

  def total_duration
    @total_duration ||= sense_durations.values.sum
  end

  def impact_ratios
    @impact_ratios ||= calculate_impact_ratios
  end

  def activities
    @activities ||= user.activities.where(occurred_on: start_date..end_date)
  end

  def extensions
    @extensions ||= user.extensions.includes(:impacts)
  end

  private

  def calculate_date_range
    case period
    when "week"
      @start_date = Date.today.beginning_of_week
      @end_date = Date.today.end_of_week
    when "month"
      @start_date = Date.today.beginning_of_month
      @end_date = Date.today.end_of_month
    else
      @start_date = Date.today
      @end_date = Date.today
    end
  end

  def calculate_impact_ratios
    ratios = {}

    if total_duration > 0
      senses.each do |sense|
        ratios[sense.id] = sense_durations[sense.id].to_f / total_duration
      end
    else
      # Fall back to the proportion of extensions impacting each sense
      impact_counts = senses.each_with_object({}) { |sense, h| h[sense.id] = sense.extensions.size }
      total_impacts = impact_counts.values.sum

      if total_impacts > 0
        senses.each do |sense|
          ratios[sense.id] = impact_counts[sense.id].to_f / total_impacts
        end
      else
        equal_ratio = 1.0 / [ senses.size, 1 ].max
        senses.each do |sense|
          ratios[sense.id] = equal_ratio
        end
      end
    end

    ratios
  end
end
