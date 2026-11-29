defmodule Ctps.Data.LevelOneFormSchema do
  use TypedEctoSchema
  import Ecto.Changeset

  typed_embedded_schema do
    field :class_slug, :string
    field :background_slug, :string
    field :for, :integer
    field :dex, :integer
    field :con, :integer
    field :int, :integer
    field :wis, :integer
    field :cha, :integer
    field :bg_proficiencies, {:array, :string}, default: []
  end

  def changeset(form, attrs) do
    fields = __MODULE__.__schema__(:fields) -- [:id]

    form
    |> cast(attrs, fields)
    |> validate_required(fields)
  end
end
