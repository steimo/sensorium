class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :extension
  belongs_to :sense

  validates :started_at, presence: true
  validates :ended_at, presence: true
  validates :ended_at, comparison: { greater_than: :started_at }, if: :started_at

  def self.active_dates_for_year(year)
    where(started_at: Date.new(year, 1, 1).beginning_of_day..Date.new(year, 12, 31).end_of_day)
      .pluck(:started_at).map(&:to_date).to_set
  end

  def duration
    return nil unless started_at && ended_at
    (ended_at - started_at).to_i
  end

  def duration_in_seconds
    duration&.to_i
  end

  def duration_in_minutes
    duration && (duration / 60.0)
  end

  def duration_in_hours
    duration && (duration / 3600.0)
  end

  def duration_display_unit
    return "minutes" if duration.to_i <= 0
    if duration % 3600 == 0
      "hours"
    elsif duration % 60 == 0
      "minutes"
    else
      "seconds"
    end
  end

  def duration_display_value
    case duration_display_unit
    when "hours"   then duration / 3600
    when "minutes" then duration / 60
    else                duration
    end
  end
end
