class DashboardService
  NON_PRIMARY_WEIGHT = 0.5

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
    @sense_durations ||= begin
      sense_ids = senses.map(&:id).to_set
      durations = senses.each_with_object({}) { |s, h| h[s.id] = 0 }

      period_activities.each do |activity|
        next unless sense_ids.include?(activity.sense_id)

        durations[activity.sense_id] += activity.duration

        activity.extension.impacts.each do |impact|
          next if impact.primary?
          next if impact.sense_id == activity.sense_id
          next unless sense_ids.include?(impact.sense_id)

          durations[impact.sense_id] += activity.duration * NON_PRIMARY_WEIGHT
        end
      end

      durations.transform_values(&:to_i)
    end
  end

  def total_duration
    @total_duration ||= sense_durations.values.sum
  end

  def impact_ratios
    @impact_ratios ||= calculate_impact_ratios
  end

  def activities
    @activities ||= period_activities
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

  def period_activities
    @period_activities ||= user.activities.where(occurred_on: start_date..end_date).includes(extension: :impacts)
  end
end
