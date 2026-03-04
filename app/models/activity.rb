class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :extension
  belongs_to :sense

  self.ignored_columns = [:duration]

  validates :started_at, presence: true
  validates :ended_at, comparison: { greater_than: :started_at }, allow_nil: true, if: :started_at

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
