class Video < ApplicationRecord
  has_and_belongs_to_many :categories, inverse_of: :videos
  belongs_to :tv_show, optional: true # only for episodes
  belongs_to :user, optional: true
  has_many :video_views, dependent: :delete_all
  has_one_attached :video_file
  has_one_attached :trailer_file
  has_one_attached :thumbnail
  has_one_attached :poster_image
  acts_as_taggable_on :languages, :directors, :actors

  has_rich_text :synopsis
  enum :published_mode, { draft: 0, published: 1, scheduled: 2 }, default: :draft
  # query scope for featured videos and should account for the
  scope :featured, -> { where(featured: true, published_mode: :published)
                        .where("released_at <= ?", Time.current) }

  def increment_view_count!(by = 1)
    # Use a direct SQL increment to avoid race conditions
    self.class.increment_counter(:view_count, id, touch: false)
  end
end
