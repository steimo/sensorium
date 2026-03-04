class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :extension
  belongs_to :sense

  validates :duration, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 86400 }
  validates :started_at, presence: true
  validate :ended_at_after_started_at, if: -> { ended_at.present? && started_at.present? }

  def duration_in_seconds
    duration.to_i
  end

  def duration_in_minutes
    duration / 60.0
  end

  def duration_in_hours
    duration / 3600.0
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

  private

  def ended_at_after_started_at
    errors.add(:ended_at, "must be after started at") if ended_at <= started_at
  end
end
