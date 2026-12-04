defmodule Ctps.Repo.Migrations.SeedToolCategoryProficiencies do
  use Ecto.Migration

  # Idempotent for two cases:
  # - fresh DB: name doesn't exist → INSERT
  # - legacy DB: name exists as kind=:tool (seeded from equipments whose
  #   categoria has the same name) → UPDATE to the new kind, drop equipment_id
  @categories [
    {"tool_category", "Ferramentas de Artesão"},
    {"tool_category", "Ferramentas de Ladrão"},
    {"tool_category", "Kit de Herbalismo"},
    {"musical_instrument", "Instrumento Musical"}
  ]

  def up do
    for {kind, name} <- @categories do
      execute """
      UPDATE ctps.proficiencies
      SET kind = '#{kind}', equipment_id = NULL
      WHERE name = '#{escape(name)}' AND kind = 'tool'
      """

      execute """
      INSERT INTO ctps.proficiencies (kind, name, inserted_at, updated_at)
      SELECT '#{kind}', '#{escape(name)}', now(), now()
      WHERE NOT EXISTS (
        SELECT 1 FROM ctps.proficiencies WHERE name = '#{escape(name)}'
      )
      """
    end
  end

  def down do
    names = Enum.map_join(@categories, ",", fn {_k, n} -> "'#{escape(n)}'" end)
    execute "DELETE FROM ctps.proficiencies WHERE name IN (#{names})"
    # NOTE: lossy — the original equipment_id on reclassified rows is gone.
  end

  defp escape(s), do: String.replace(s, "'", "''")
end
