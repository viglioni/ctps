defmodule Shared.Data do
  alias Catalog.Data.BackgroundSchema
  alias Catalog.Data.ClassSchema
  alias Catalog.Data.ProficiencyExtendedSchema
  alias Shared.Monad, as: M
  require M

  @spec fetch_proficiencies(a | M.m(a)) :: M.m(a) when a: var
  def fetch_proficiencies(schemaM) when M.is_monad(schemaM),
    do: M.bind(schemaM, &fetch_proficiencies/1)

  def fetch_proficiencies(%BackgroundSchema{} = bg) do
    M.tryM(bg, fn bg ->
      bg = Ctps.Repo.preload(bg, :proficiencies)

      extended =
        Enum.map(bg.proficiencies, &ProficiencyExtendedSchema.from_proficiency(&1, bg.name))

      %{bg | extended_proficiencies: extended}
    end)
  end

  def fetch_proficiencies(%ClassSchema{} = class) do
    M.tryM(class, fn class ->
      class = Ctps.Repo.preload(class, class_proficiencies: :proficiency)

      extended =
        Enum.map(class.class_proficiencies, &ProficiencyExtendedSchema.from_join(&1, class.name))

      %{class | extended_proficiencies: extended}
    end)
  end
end
