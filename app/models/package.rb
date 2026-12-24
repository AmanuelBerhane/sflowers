class Package < ApplicationRecord
  has_one_attached :image
  has_many :orders, as: :orderable, dependent: :nullify

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(featured: :desc, price: :asc, created_at: :desc) }

  def included_list
    items_included.to_s.split(/[\r\n]+/).map(&:strip).reject(&:blank?)
  end

  def display_name
    "#{name} (ETB #{format('%.2f', price)})"
  end
end
