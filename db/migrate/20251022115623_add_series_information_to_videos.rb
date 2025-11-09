class AddSeriesInformationToVideos < ActiveRecord::Migration[8.0]
  def change
    add_column :videos, :tv_show_season_number, :integer, null: true
    add_column :videos, :tv_show_episode_number, :integer, null: true
  end
end
