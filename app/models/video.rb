class Video < ApplicationRecord
  has_and_belongs_to_many :categories, inverse_of: :videos
  belongs_to :tv_show, optional: true # only for episodes
  has_one_attached :file
  has_one_attached :thumbnail
end
