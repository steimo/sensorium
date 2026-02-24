class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :extension
  belongs_to :sense

  validates :duration, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 1440 }
  validates :occurred_on, presence: true

  def duration_in_minutes
    duration.to_f
  end

  def duration_in_hours
    duration / 60.0
  end
end
