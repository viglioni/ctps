defmodule Ctps.Repo.Migrations.SeedClassArmorWeaponProficiencies do
  use Ecto.Migration

  @new_weapon_subcategories ["Armas Marciais Leves", "Armas Marciais Finas"]

  # {class_slug, [proficiency_name, ...]}
  @armor %{
    "barbarian" => ["Armaduras Leves", "Armaduras Médias", "Escudos"],
    "bard" => ["Armaduras Leves"],
    "warlock" => ["Armaduras Leves"],
    "cleric" => ["Armaduras Leves", "Armaduras Médias", "Escudos"],
    "druid" => ["Armaduras Leves", "Armaduras Médias", "Escudos"],
    "sorcerer" => [],
    "ranger" => ["Armaduras Leves", "Armaduras Médias", "Escudos"],
    "fighter" => ["Armaduras Leves", "Armaduras Médias", "Armaduras Pesadas", "Escudos"],
    "rogue" => ["Armaduras Leves"],
    "wizard" => [],
    "monk" => [],
    "paladin" => ["Armaduras Leves", "Armaduras Médias", "Armaduras Pesadas", "Escudos"]
  }

  @weapons %{
    "barbarian" => ["Armas Simples", "Armas Marciais"],
    "bard" => ["Armas Simples"],
    "warlock" => ["Armas Simples"],
    "cleric" => ["Armas Simples"],
    "druid" => ["Armas Simples"],
    "sorcerer" => ["Armas Simples"],
    "ranger" => ["Armas Simples", "Armas Marciais"],
    "fighter" => ["Armas Simples", "Armas Marciais"],
    "rogue" => ["Armas Simples", "Armas Marciais Leves", "Armas Marciais Finas"],
    "wizard" => ["Armas Simples"],
    "monk" => ["Armas Simples", "Armas Marciais Leves"],
    "paladin" => ["Armas Simples", "Armas Marciais"]
  }

  def up do
    now = "NOW()"

    for name <- @new_weapon_subcategories do
      execute """
      INSERT INTO ctps.proficiencies (kind, name, inserted_at, updated_at)
      VALUES ('combat_category', '#{escape(name)}', #{now}, #{now})
      """
    end

    for {class_slug, names} <- Map.merge(@armor, @weapons, fn _k, a, b -> a ++ b end),
        name <- names do
      execute """
      INSERT INTO ctps.class_proficiencies (class_slug, proficiency_id, quantity, pick)
      VALUES (
        '#{class_slug}',
        (SELECT id FROM ctps.proficiencies WHERE name = '#{escape(name)}'),
        1, false
      )
      """
    end
  end

  def down do
    classes = Map.keys(@armor)

    all_names =
      (Map.values(@armor) ++ Map.values(@weapons))
      |> List.flatten()
      |> Enum.uniq()

    names_in = Enum.map_join(all_names, ",", &"'#{escape(&1)}'")
    classes_in = Enum.map_join(classes, ",", &"'#{&1}'")

    execute """
    DELETE FROM ctps.class_proficiencies
    WHERE class_slug IN (#{classes_in})
      AND proficiency_id IN (SELECT id FROM ctps.proficiencies WHERE name IN (#{names_in}))
    """

    sub_in = Enum.map_join(@new_weapon_subcategories, ",", &"'#{escape(&1)}'")

    execute """
    DELETE FROM ctps.proficiencies WHERE kind = 'combat_category' AND name IN (#{sub_in})
    """
  end

  defp escape(s), do: String.replace(s, "'", "''")
end
