class PagesController < ApplicationController
  def index
    @featured_videos = Video.featured.limit(5).includes(:categories, :user)
  end
end
