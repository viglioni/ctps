defmodule Catalog.Data.JoinClassProficiencySchema do
  use TypedEctoSchema
  import Ecto.Changeset

  alias Catalog.Data.ClassSchema
  alias Catalog.Data.ProficiencySchema

  @schema_prefix "ctps"
  @primary_key false

  typed_schema "class_proficiencies" do
    belongs_to :class, ClassSchema,
      foreign_key: :class_slug,
      references: :slug,
      type: :string,
      primary_key: true

    belongs_to :proficiency, ProficiencySchema, primary_key: true

    field :quantity, :integer, default: 1
    field :pick, :boolean, default: false
  end

  @required ~w(class_slug proficiency_id)a
  @optional ~w(quantity pick)a

  @doc false
  def changeset(join, attrs) do
    join
    |> cast(attrs, @required ++ @optional)
    |> validate_required(@required)
    |> validate_number(:quantity, greater_than_or_equal_to: 1)
  end
end
