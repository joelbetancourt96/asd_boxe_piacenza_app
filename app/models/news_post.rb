class NewsPost < ApplicationRecord
  TITLE_MAX_LENGTH = 120
  MAX_IMAGES = 8
  MAX_IMAGE_SIZE = 8.megabytes
  ALLOWED_IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze

  has_many_attached :images

  attr_accessor :removed_image_ids

  validates :title, presence: true, length: { maximum: TITLE_MAX_LENGTH }
  validates :event_date, presence: true
  validate :validate_images

  scope :recent_first, -> { order(event_date: :desc, created_at: :desc, id: :desc) }

  private

  def validate_images
    blobs = image_blobs_for_validation

    if blobs.size > MAX_IMAGES
      errors.add(:images, :too_many, count: MAX_IMAGES)
    end

    blobs.each do |blob|
      unless ALLOWED_IMAGE_TYPES.include?(blob.content_type.to_s)
        errors.add(:images, :invalid_content_type, filename: blob.filename)
      end

      next unless blob.byte_size.to_i > MAX_IMAGE_SIZE

      errors.add(:images, :file_too_large, filename: blob.filename, max_size: MAX_IMAGE_SIZE / 1.megabyte)
    end
  end

  def image_blobs_for_validation
    change = attachment_changes["images"]
    blobs = if change.respond_to?(:blobs)
      change.blobs
    else
      persisted_image_blobs
    end

    blobs.reject { |blob| removable_blob_ids.include?(blob.id) }
  end

  def removable_blob_ids
    return [] if removed_image_ids.blank? || !persisted?

    ActiveStorage::Attachment.where(record: self, name: "images", id: removed_image_ids).pluck(:blob_id)
  end

  def persisted_image_blobs
    return [] unless persisted?

    ActiveStorage::Attachment.where(record: self, name: "images").includes(:blob).map(&:blob)
  end
end
