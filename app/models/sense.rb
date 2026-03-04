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
    activities.where(started_at: start_date.beginning_of_day..end_date.end_of_day)
              .sum { |a| a.duration.to_i }
  end

  def total_duration_today
    total_duration_for_period(Date.today)
  end

  private

  def record_limit
    if user.senses.count >= RECORD_LIMIT
      errors.add(:base, "Maximum of #{RECORD_LIMIT} senses allowed per user.")
    end
  end
end
