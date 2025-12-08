class VideoView < ApplicationRecord
  belongs_to :video, counter_cache: false
  belongs_to :user, optional: true

  validates :viewer_token, presence: true
  validates :watched_seconds, numericality: { greater_than_or_equal_to: 0 }
  validates :watched_percent, numericality: { greater_than_or_equal_to: 0 }
end
