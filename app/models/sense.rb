class Sense < ApplicationRecord

  RECORD_LIMIT = 5 # namely sight, smell, touch, taste, and hearing

  belongs_to :user
  has_many :impacts, dependent: :destroy
  has_many :extensions, through: :impacts
  has_many :activities, dependent: :destroy

  validate :record_limit, on: :create

  def total_duration_today
    activities.where(occurred_on: Date.today).sum(:duration)
  end

  private

  def record_limit
    if user.senses.count >= RECORD_LIMIT
      errors.add(:base, "Maximum of #{RECORD_LIMIT} senses allowed per user.")
    end
  end
end
