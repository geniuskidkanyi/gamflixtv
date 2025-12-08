class Avo::Resources::Video < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }
  #
  self.grid_view = {
    card: ->  do
      {
        cover_url: record.thumbnail.attached? ? Rails.application.routes.url_helpers.rails_blob_url(record.thumbnail, only_path: true) : nil,
        title: record.title,
        description: record.description || "No description"
      }
    end
  }


   def fields
    # ---------- ID / Meta ----------
    field :id, as: :id
    field :title, as: :text
    # ---------- Video Details ----------
    panel name: "Video Details" do
      field :description, as: :textarea

      # STI: stores "Movie" or "Episode" in the `type` column
      field :type, as: :select, options: [ "Movie", "Episode" ], name: "Content Type"

      field :run_time, as: :text, help: "Format like: '2h 12m' or '132 min'"
      field :languages, as: :tags, acts_as_taggable_on: :languages, multiple: true, name: "Languages", help: "Wollof, Mandinka, English, etc."
      field :synopsis, as: :trix
    end

    # ---------- Playback & Episode Info ----------
    panel name: "Playback & Episode Info" do
      # tv_show association - only relevant when type == "Episode"
      field :tv_show, as: :belongs_to, optional: true,
            help: "Associate an Episode to a TV Show (leave blank for Movies)"

      field :tv_show_season_number, as: :number, name: "Season #",
            help: "Episode season number (only for episodes)"

      field :tv_show_episode_number, as: :number, name: "Episode #",
            help: "Episode number within the season (only for episodes)"
    end

    # ---------- Media ----------
    panel name: "Media" do
      # ActiveStorage attachments
      field :video_file, as: :file, help: "Upload the main video (Movie or Episode)"
      field :trailer_file, as: :file, help: "Optional: upload a trailer video"
      field :poster_image, as: :file, help: "Main artwork / poster"
      field :thumbnail, as: :file, help: "Small thumbnail used in listings"
    end



    # ---------- Associations ----------
    panel name: "Associations" do
      field :user, as: :belongs_to, optional: true, help: "Primary creator/channel*"
      field :directors, as: :tags, acts_as_taggable_on: :directors, name: "Directors", help: "Director names"
      field :actors, as: :tags, acts_as_taggable_on: :actors, name: "Actors", help: "Actor names"
      field :categories, as: :has_and_belongs_to_many, inverse_of: :videos
    end

    # ---------- Timestamps / Admin only metadata ----------
    panel name: "Timestamps" do
      field :created_at, as: :date_time, only_on: :show
      field :updated_at, as: :date_time, only_on: :show
    end

    # ---------- Scheduling & Publishing ----------
    panel name: "Scheduling & Publishing" do
      # Show status - map integer values to readable labels
      field :published_mode, as: :select,
        enum: ::Video.published_modes,
            help: "Draft = not visible, Published = live, Scheduled = publish on released_at"

      field :released_at, as: :date_time, help: "When this goes live (used when Scheduled)"
      field :unpublished_at, as: :date_time, help: "Optional: when to unpublish"
      field :featured, as: :boolean, help: "Mark this video as featured content"
    end
  end
end
