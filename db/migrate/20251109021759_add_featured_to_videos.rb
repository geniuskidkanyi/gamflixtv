class AddFeaturedToVideos < ActiveRecord::Migration[8.0]
  def change
    add_column :videos, :featured, :boolean
  end
end
