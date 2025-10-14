class AddTvShowToVideos < ActiveRecord::Migration[8.0]
  def change
    add_reference :videos, :tv_show, null: true, foreign_key: true
  end
end
