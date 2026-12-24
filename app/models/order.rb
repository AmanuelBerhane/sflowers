class Order < ApplicationRecord
  FULFILLMENT_TYPES = %w[delivery pickup].freeze
  PAYMENT_METHODS = %w[pay_now pay_later].freeze
  PAYMENT_STATUSES = %w[unpaid pending_verification verified rejected].freeze
  ORDER_STATUSES = %w[pending confirmed completed cancelled].freeze

  belongs_to :orderable, polymorphic: true
  has_one_attached :receipt_image

  def selected_item
    @selected_item.presence || (orderable.present? ? "#{orderable_type}:#{orderable_id}" : nil)
  end

  attr_writer :selected_item

  validates :customer_name, presence: true
  validates :customer_phone, presence: true
  validates :fulfillment_type, inclusion: { in: FULFILLMENT_TYPES }
  validates :delivery_address, presence: true, if: -> { fulfillment_type == "delivery" }
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validates :payment_status, inclusion: { in: PAYMENT_STATUSES }
  validates :order_status, inclusion: { in: ORDER_STATUSES }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :receipt_required_for_pay_now

  before_validation :assign_defaults, on: :create

  scope :recent, -> { order(created_at: :desc) }

  def item_title
    return "Selected Item" unless orderable

    orderable.respond_to?(:name) ? orderable.name : orderable.title
  end

  def verify_payment!
    update!(
      payment_status: "verified",
      order_status: order_status == "pending" ? "confirmed" : order_status,
      verified_at: Time.current
    )
  end

  def reject_payment!
    update!(
      payment_status: "rejected",
      verified_at: nil
    )
  end

  private

  def assign_defaults
    self.order_number ||= "FLW-#{Time.current.strftime('%Y%m%d')}-#{SecureRandom.alphanumeric(4).upcase}"
    self.quantity ||= 1
    self.order_status ||= "pending"
    self.payment_status = payment_method == "pay_now" ? "pending_verification" : "unpaid"

    if total_price.blank? && orderable.respond_to?(:price) && orderable.price.present?
      self.total_price = orderable.price.to_d * quantity
    end
  end

  def receipt_required_for_pay_now
    if payment_method == "pay_now" && !receipt_image.attached?
      errors.add(:receipt_image, "must be attached when paying now")
    end
  end
end
