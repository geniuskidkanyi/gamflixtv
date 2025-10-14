class Episode < Video
  belongs_to :tv_show
  # Inherits relationships and attachments from Video
end
