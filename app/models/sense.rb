class Sense < ApplicationRecord
  RECORD_LIMIT = 5 # namely sight, smell, touch, taste, and hearing

  belongs_to :user
  has_many :impacts, dependent: :destroy
  has_many :extensions, through: :impacts
  has_many :activities, dependent: :destroy

  validates :name, presence: true
  validate :record_limit, on: :create

  def total_duration_for_period(start_date, end_date = nil)
    end_date ||= start_date
    activities.where(occurred_on: start_date..end_date).sum(:duration)
  end

  def total_duration_today
    total_duration_for_period(Date.today)
  end

  def activity_streak
    dates = activities.where(occurred_on: ..Date.today).order(occurred_on: :desc).distinct.pluck(:occurred_on)
    return 0 if dates.empty?

    streak = 0
    expected_date = dates.first

    dates.each do |date|
      if date == expected_date
        streak += 1
        expected_date -= 1
      else
        break
      end
    end

    streak
  end

  private

  def record_limit
    if user.senses.count >= RECORD_LIMIT
      errors.add(:base, "Maximum of #{RECORD_LIMIT} senses allowed per user.")
    end
  end
end
