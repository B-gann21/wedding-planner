class WeddingPost < ApplicationRecord
  has_one_attached :photo

  validates :title, :body, presence: true
  validate :end_times_follow_start_times
  validate :photo_is_an_image

  def calendar_event?(event)
    %w[wedding rehearsal].include?(event) &&
      public_send("#{event}_at").present? &&
      public_send("#{event}_ends_at").present?
  end

  private

  def end_times_follow_start_times
    errors.add(:wedding_ends_at, "must be after the wedding starts") if wedding_at && wedding_ends_at && wedding_ends_at <= wedding_at
    errors.add(:rehearsal_ends_at, "must be after the rehearsal starts") if rehearsal_at && rehearsal_ends_at && rehearsal_ends_at <= rehearsal_at
  end

  def photo_is_an_image
    return unless photo.attached?

    errors.add(:photo, "must be a JPEG, PNG, GIF or WebP under 10 MB") unless
      photo.content_type.in?(%w[image/jpeg image/png image/gif image/webp]) && photo.byte_size <= 10.megabytes
  end
end
