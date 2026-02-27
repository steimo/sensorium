class DashboardService
  attr_reader :user, :view, :date, :start_date, :end_date

  def initialize(user, view: "today", date: Date.today)
    @user = user
    @view = view
    @date = date.is_a?(String) ? Date.parse(date) : date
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
    @extensions ||= user.extensions.includes(:impacts, primary_impact: :sense)
  end

  private

  def calculate_date_range
    case view
    when "week"
      @start_date = date.beginning_of_week
      @end_date = date.end_of_week
    when "month"
      @start_date = date.beginning_of_month
      @end_date = date.end_of_month
    else
      @start_date = date
      @end_date = date
    end
  end

  def calculate_impact_ratios
    ratios = {}

    if total_duration > 0
      senses.each do |sense|
        ratios[sense.id] = sense_durations[sense.id].to_f / total_duration
      end
    else
      equal_ratio = 1.0 / [ senses.size, 1 ].max
      senses.each do |sense|
        ratios[sense.id] = equal_ratio
      end
    end

    ratios
  end
end
