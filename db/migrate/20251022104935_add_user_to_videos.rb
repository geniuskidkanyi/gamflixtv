class AddUserToVideos < ActiveRecord::Migration[8.0]
  def change
    add_reference :videos, :user, null: true, foreign_key: true
  end
end
