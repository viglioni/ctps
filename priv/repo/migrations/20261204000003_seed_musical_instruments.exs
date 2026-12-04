defmodule Ctps.Repo.Migrations.SeedMusicalInstruments do
  use Ecto.Migration

  # D&D 5.5e PHB 2024 — 10 musical instruments.
  @instruments [
    "Alaúde",
    "Charamela",
    "Flauta",
    "Flauta de Pã",
    "Gaita de Foles",
    "Lira",
    "Saltério",
    "Tambor",
    "Trompa",
    "Viola"
  ]

  def up do
    equipment_values =
      Enum.map_join(@instruments, ",", fn n ->
        "('#{escape(n)}', 'musical_instrument', now(), now())"
      end)

    # Idempotent: skip anything already present by name.
    execute """
    INSERT INTO ctps.equipments (name, kind, inserted_at, updated_at)
    SELECT v.name, v.kind::ctps.equipment_kind, v.inserted_at, v.updated_at
    FROM (VALUES #{equipment_values}) AS v(name, kind, inserted_at, updated_at)
    WHERE NOT EXISTS (SELECT 1 FROM ctps.equipments e WHERE e.name = v.name)
    """

    # One proficiency per instrument. Idempotent on (kind, equipment_id).
    execute """
    INSERT INTO ctps.proficiencies (kind, name, equipment_id, inserted_at, updated_at)
    SELECT 'musical_instrument', e.name, e.id, now(), now()
    FROM ctps.equipments e
    WHERE e.kind = 'musical_instrument'
      AND NOT EXISTS (
        SELECT 1 FROM ctps.proficiencies p
        WHERE p.equipment_id = e.id AND p.kind = 'musical_instrument'
      )
    """
  end

  def down do
    names = Enum.map_join(@instruments, ",", &"'#{escape(&1)}'")

    execute """
    DELETE FROM ctps.proficiencies
    WHERE kind = 'musical_instrument'
      AND name IN (#{names})
    """

    execute """
    DELETE FROM ctps.equipments
    WHERE kind = 'musical_instrument'
      AND name IN (#{names})
    """
  end

  defp escape(s), do: String.replace(s, "'", "''")
end
