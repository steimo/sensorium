class Extension < ApplicationRecord
  TEMPERATURES = %w[hot cool].freeze

  belongs_to :user
  has_many :activities, dependent: :destroy
  has_many :impacts, dependent: :destroy
  has_many :senses, through: :impacts

  validates :name, presence: true
  validates :temperature, inclusion: { in: TEMPERATURES }, allow_blank: true

  # Shortcut to find the primary impact
  has_one :primary_impact, -> { where(primary: true) }, class_name: "Impact"
  # Shortcut to find the primary sense
  has_one :primary_sense, through: :primary_impact, source: :sense

  # Validation to ensure only one sense is marked as primary per extension
  validate :single_primary_impact

  def hot?
    temperature == "hot"
  end

  def cool?
    temperature == "cool"
  end

  def tetrad_complete?
    enhances.present? && obsolesces.present? && retrieves.present? && reverses.present?
  end

  def tetrad_started?
    enhances.present? || obsolesces.present? || retrieves.present? || reverses.present?
  end

  private

  def single_primary_impact
    if impacts.select(&:primary?).size > 1
      errors.add(:base, "An extension can only have one primary sense")
    end
  end
end
