class TvShow < ApplicationRecord
  has_many :episodes, class_name: "Episode"
  has_one_attached :cover_image
end
