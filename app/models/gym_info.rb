class GymInfo < ApplicationRecord
  CACHE_KEY = "gym_info_global"
  MAX_LENGTHS = {
    gym_name: 100,
    zip_code: 10,
    city: 50,
    vat_number: 11,
    fiscal_code: 16
  }.freeze

  before_validation :mark_as_singleton

  validates :gym_name, presence: true, length: { maximum: MAX_LENGTHS[:gym_name] }
  validates :gym_address, presence: true
  validates :zip_code, length: { maximum: MAX_LENGTHS[:zip_code] }, allow_blank: true
  validates :city, presence: true, length: { maximum: MAX_LENGTHS[:city] }
  validates :info_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :vat_number, presence: true, length: { maximum: MAX_LENGTHS[:vat_number] }
  validates :fiscal_code, length: { maximum: MAX_LENGTHS[:fiscal_code] }, allow_blank: true
  validate :single_record_only, on: :create

  after_commit :clear_cache

  def self.current
    Rails.cache.fetch(CACHE_KEY, expires_in: 24.hours) { first }
  end

  private

  def mark_as_singleton
    self.singleton = true
  end

  def single_record_only
    return unless GymInfo.exists?

    errors.add(:base, :single_record_exists)
  end

  def clear_cache
    Rails.cache.delete(CACHE_KEY)
  end
end
