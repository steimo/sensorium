class DashboardService
  attr_reader :user, :start_date, :end_date

  def initialize(user, date: Date.today)
    @user = user
    @start_date = date
    @end_date = date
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
    @activities ||= user.activities.where(started_at: start_date.beginning_of_day..end_date.end_of_day)
  end

  def yearly_activity_dates
    @yearly_activity_dates ||= user.activities
      .where(started_at: Date.new(start_date.year, 1, 1).beginning_of_day..Date.new(start_date.year, 12, 31).end_of_day)
      .pluck(:started_at)
      .map(&:to_date)
      .uniq
  end

  def extensions
    @extensions ||= user.extensions.includes(:impacts, primary_impact: :sense)
  end

  private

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
