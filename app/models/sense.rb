class Sense < ApplicationRecord
  belongs_to :user
  has_many :impacts, dependent: :destroy
  has_many :extensions, through: :impacts
  has_many :activities

  def total_duration_today
    activities.where(occurred_on: Date.today).sum(:duration)
  end
end
