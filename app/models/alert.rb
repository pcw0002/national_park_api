class Alert < ApplicationRecord
  belongs_to :park

  validates :park_code, presence: true
  validates :title, presence: true
  validates :category, presence: true

  # Scope for active alerts (indexed within last 30 days)
  scope :active, -> { where("last_indexed_date >= ?", 30.days.ago) }
end
