class CreateTvShows < ActiveRecord::Migration[8.0]
  def change
    create_table :tv_shows do |t|
      t.string :title
      t.text :description

      t.timestamps
    end
  end
end
