defmodule Catalog.Data.ProficiencyExtendedSchema do
  @moduledoc """
  Flattened projection of a `Catalog.Data.ProficiencySchema` plus the join-row
  metadata used by classes (`quantity` and `pick`). Backgrounds also use this
  shape with defaults — `quantity: 1, pick: false` — so the UI can treat both
  sources uniformly.
  """

  alias Catalog.Data.JoinClassProficiencySchema
  alias Catalog.Data.ProficiencySchema

  @type t :: %__MODULE__{
          id: integer(),
          kind: atom(),
          name: String.t(),
          description: String.t() | nil,
          skill_attr: atom() | nil,
          equipment_id: integer() | nil,
          category_id: integer() | nil,
          quantity: pos_integer(),
          pick: boolean(),
          origin: String.t() | nil
        }

  defstruct [
    :id,
    :kind,
    :name,
    :description,
    :skill_attr,
    :equipment_id,
    :category_id,
    :origin,
    quantity: 1,
    pick: false
  ]

  @doc """
  Builds from a bare `ProficiencySchema` with defaults (qty=1, pick=false).
  `origin` is the human-readable source (e.g. background name).
  """
  @spec from_proficiency(ProficiencySchema.t(), String.t()) :: t()
  def from_proficiency(%ProficiencySchema{} = p, origin) do
    %__MODULE__{
      id: p.id,
      kind: p.kind,
      name: p.name,
      description: p.description,
      skill_attr: p.skill_attr,
      equipment_id: p.equipment_id,
      category_id: p.category_id,
      origin: origin
    }
  end

  @doc """
  Builds from a `JoinClassProficiencySchema` row with `:proficiency` preloaded.
  `origin` is the human-readable source (e.g. class name); `quantity` and
  `pick` come from the join row.
  """
  @spec from_join(JoinClassProficiencySchema.t(), String.t()) :: t()
  def from_join(%JoinClassProficiencySchema{proficiency: %ProficiencySchema{} = p} = cp, origin) do
    %{from_proficiency(p, origin) | quantity: cp.quantity, pick: cp.pick}
  end
end
