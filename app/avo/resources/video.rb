class Avo::Resources::Video < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :title, as: :text
    field :description, as: :textarea
    field :type, as: :select, options: [ "Movie", "Episode" ]
    field :thumbnail, as: :file, show_on_index: false
    field :file, as: :file, show_on_index: false
    field :categories, as: :has_and_belongs_to_many
    field :tv_show, as: :belongs_to, optional: true
  end
end
