class AddRunTimeToVideos < ActiveRecord::Migration[8.0]
  def change
    add_column :videos, :run_time, :string
    add_column :videos, :published_mode, :integer, default: 0, null: false
    add_column :videos, :released_at, :datetime, null: true
    add_column :videos, :unpublished_at, :datetime, null: true
  end
end
