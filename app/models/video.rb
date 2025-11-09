class Video < ApplicationRecord
  has_and_belongs_to_many :categories, inverse_of: :videos
  belongs_to :tv_show, optional: true # only for episodes
  belongs_to :user, optional: true
  has_one_attached :video_file
  has_one_attached :thumbnail
  has_one_attached :poster_image
  acts_as_taggable_on :languages, :directors, :actors
  has_rich_text :synopsis
end
