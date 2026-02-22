class Extension < ApplicationRecord
  belongs_to :user
  has_many :activities, dependent: :destroy
  has_many :impacts, dependent: :destroy
  has_many :senses, through: :impacts

  validates :name, presence: true

  # Shortcut to find the primary impact
  has_one :primary_impact, -> { where(primary: true) }, class_name: "Impact"
  # Shortcut to find the primary sense
  has_one :primary_sense, through: :primary_impact, source: :sense

  # Validation to ensure only one sense is marked as primary per extension
  validate :single_primary_impact

  private

  def single_primary_impact
    if impacts.select(&:primary?).size > 1
      errors.add(:base, "An extension can only have one primary sense")
    end
  end
end
