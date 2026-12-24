class PortfolioItem < ApplicationRecord
  CATEGORIES = %w[Bouquets Weddings Events Seasonal Sympathy].freeze

  has_one_attached :image
  has_many :orders, as: :orderable, dependent: :nullify

  validates :title, presence: true
  validates :category, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :ordered, -> { order(featured: :desc, position: :asc, created_at: :desc) }
  scope :featured, -> { where(featured: true) }

  def display_name
    title
  end
end
