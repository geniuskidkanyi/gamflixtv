class AddViewCountToVideos < ActiveRecord::Migration[8.0]
  def change
    # Prefer storing duration in seconds for reliable calculations
    add_column :videos, :duration_seconds, :integer, comment: "Video duration in seconds"
    add_column :videos, :view_count, :integer, default: 0, null: false
  end
end
