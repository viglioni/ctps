defmodule Catalog.Data.ClassSchema do
  use TypedEctoSchema
  import Ecto.Changeset

  alias Catalog.Data.AttrPair
  alias Catalog.Data.JoinClassProficiencySchema
  alias Catalog.Data.ProficiencySchema

  @schema_prefix "ctps"
  @primary_key {:slug, :string, autogenerate: false}

  typed_schema "classes" do
    field :name, :string
    field :hit_die, :integer
    field :main_attrs, {:array, Ecto.Enum}, values: Ctps.attributes()
    field :main_attrs_bin_op, Ecto.Enum, values: [:or, :and]
    field :saves, AttrPair
    field :skill_number, :integer
    field :init_gold_option, :integer

    field :extended_proficiencies, {:array, :any}, virtual: true, default: []

    has_many :class_proficiencies, JoinClassProficiencySchema, foreign_key: :class_slug

    many_to_many :proficiencies, ProficiencySchema,
      join_through: JoinClassProficiencySchema,
      join_keys: [class_slug: :slug, proficiency_id: :id]

    timestamps(type: :utc_datetime)
  end

  @required ~w(slug name hit_die main_attrs main_attrs_bin_op saves skill_number init_gold_option)a

  @doc false
  def changeset(class, attrs) do
    class
    |> cast(attrs, @required)
    |> validate_required(@required)
  end
end
