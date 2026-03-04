class DashboardService
  TIMELINE_DAYS = 60

  attr_reader :user, :start_date, :end_date

  def initialize(user)
    @user = user
    @start_date = Date.today
    @end_date = Date.today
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

  def extensions
    @extensions ||= user.extensions.includes(:impacts, primary_impact: :sense)
  end

  def timeline_data
    @timeline_data ||= build_timeline_data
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

  def build_timeline_data
    timeline_start = Date.today - (TIMELINE_DAYS - 1).days

    all_activities = user.activities
      .where(started_at: timeline_start.beginning_of_day..Date.today.end_of_day)
      .includes(:sense)

    data = senses.each_with_object({}) { |sense, h| h[sense.id] = {} }

    all_activities.each do |activity|
      next unless activity.sense_id && data.key?(activity.sense_id)

      date_key = activity.started_at.to_date.iso8601
      data[activity.sense_id][date_key] = (data[activity.sense_id][date_key] || 0) + activity.duration.to_i
    end

    data
  end
end
