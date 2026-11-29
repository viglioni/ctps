defmodule Ctps.Repo.Migrations.AddToolCategoryToProficiencies do
  use Ecto.Migration

  @artisan_tools [
    "Ferramentas de Carpinteiro",
    "Ferramentas de Cartógrafo",
    "Ferramentas de Coureiro",
    "Ferramentas de Entalhador",
    "Ferramentas de Ferreiro",
    "Ferramentas de Funileiro",
    "Ferramentas de Joalheiro",
    "Ferramentas de Oleiro",
    "Ferramentas de Pedreiro",
    "Ferramentas de Sapateiro",
    "Ferramentas de Tecelão",
    "Ferramentas de Vidreiro",
    "Suprimentos de Calígrafo"
  ]

  def up do
    alter table("proficiencies", prefix: "ctps") do
      add :category_id,
          references(:proficiencies, prefix: "ctps", on_delete: :restrict)
    end

    execute """
    ALTER TABLE ctps.proficiencies
    ADD CONSTRAINT proficiencies_category_is_tool
    CHECK (category_id IS NULL OR kind = 'tool')
    """

    names = Enum.map_join(@artisan_tools, ",", &"'#{escape(&1)}'")

    execute """
    UPDATE ctps.proficiencies
    SET category_id = (SELECT id FROM ctps.proficiencies WHERE name = 'Ferramentas de Artesão')
    WHERE name IN (#{names})
    """
  end

  def down do
    execute "ALTER TABLE ctps.proficiencies DROP CONSTRAINT proficiencies_category_is_tool"

    alter table("proficiencies", prefix: "ctps") do
      remove :category_id
    end
  end

  defp escape(s), do: String.replace(s, "'", "''")
end
