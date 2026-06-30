class Invoice < ApplicationRecord
  STATUSES = %w[pending paid failed].freeze

  validates :customer_name, :amount, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }

  scope :paid_between, ->(from, to) {
    where(status: "paid", paid_at: from..to)
  }
end
