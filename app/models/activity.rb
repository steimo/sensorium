class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :extension
  belongs_to :sense

  validates :duration, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 86_400 }
  validates :occurred_on, presence: true

  def duration_in_minutes
    duration / 60.0
  end

  def duration_in_hours
    duration / 3600.0
  end

end
