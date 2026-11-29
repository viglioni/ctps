defmodule Catalog.Data.BackgroundSchema do
  use TypedEctoSchema
  import Ecto.Changeset

  alias Catalog.Data.AttrTriple
  alias Catalog.Data.JoinBackgroundProficiencySchema
  alias Catalog.Data.ProficiencySchema

  @schema_prefix "ctps"
  @primary_key {:slug, :string, autogenerate: false}

  typed_schema "backgrounds" do
    field :name, :string
    field :description, :string
    field :attrs, AttrTriple
    field :gold_option, :integer
    field :feat_slug, :string
    field :extended_proficiencies, {:array, :any}, virtual: true, default: []

    many_to_many :proficiencies, ProficiencySchema,
      join_through: JoinBackgroundProficiencySchema,
      join_keys: [background_slug: :slug, proficiency_id: :id]
  end

  @required ~w(slug name description attrs gold_option feat_slug)a

  @doc false
  def changeset(background, attrs) do
    background
    |> cast(attrs, @required)
    |> validate_required(@required)
  end
end
