class CreateVideoViews < ActiveRecord::Migration[8.0]
 def change
    create_table :video_views do |t|
      t.references :video, null: false, foreign_key: true
      t.references :user, foreign_key: true, null: true  # optional
      t.string :viewer_token, null: false                # cookie/local id for anonymous
      t.integer :watched_seconds, null: false
      t.decimal :watched_percent, precision: 5, scale: 2, null: false
      t.date :view_date, null: false                    # for dedupe per day
      t.string :user_agent
      t.string :ip_address

      t.timestamps
    end

    # Ensure a viewer increments once per day per video
    add_index :video_views, [:video_id, :viewer_token, :view_date], unique: true, name: "index_video_views_unique_per_viewer_per_day"
    add_index :video_views, :view_date
  end
end
