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
    @sense_durations ||= calculate_sense_durations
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

  def calculate_sense_durations
    durations = senses.each_with_object({}) { |sense, hash| hash[sense.id] = 0 }
    sense_ids = Set.new(durations.keys)

    extension_impacts = extensions.each_with_object({}) do |ext, map|
      map[ext.id] = ext.impacts.map(&:sense_id).to_set
    end

    activities.each do |activity|
      duration = activity.duration.to_i
      impacted = extension_impacts[activity.extension_id] || Set.new
      all_senses = impacted | Set[activity.sense_id]

      all_senses.each do |sid|
        durations[sid] += duration if sense_ids.include?(sid)
      end
    end

    durations
  end
end
