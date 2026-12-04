defmodule Ctps.Repo.Migrations.CleanupPlaceholderEquipments do
  use Ecto.Migration

  def up do
    # Reclassify the "Instrumento Musical" proficiency (previously set as
    # musical_instrument by migration 20261127000003) to the category kind,
    # now that we're introducing the specific/category split for instruments
    # mirroring the tool/tool_category split.
    execute """
    UPDATE ctps.proficiencies
    SET kind = 'musical_instrument_category'
    WHERE name = 'Instrumento Musical'
      AND kind = 'musical_instrument'
      AND equipment_id IS NULL
    """

    # Remove placeholder equipments — they're proficiency categories, not
    # actual items. Safe because the matching proficiencies were already
    # cut loose (equipment_id = NULL) in migration 20261127000003.
    execute """
    DELETE FROM ctps.equipments
    WHERE name IN ('Instrumento Musical', 'Ferramentas de Artesão')
    """

    # Allow sub_kind to be null (musical instruments won't carry one).
    alter table("equipments", prefix: "ctps") do
      modify :sub_kind, :string, null: true
    end

    # Tighten the proficiency CHECK to enforce equipment_id for the
    # specific musical_instrument kind, keeping it symmetric with tool.
    execute "ALTER TABLE ctps.proficiencies DROP CONSTRAINT proficiencies_equipment_id_required"

    execute """
    ALTER TABLE ctps.proficiencies
    ADD CONSTRAINT proficiencies_equipment_id_required
    CHECK (
      (kind IN ('weapon','armor','tool','musical_instrument') AND equipment_id IS NOT NULL)
      OR
      (kind NOT IN ('weapon','armor','tool','musical_instrument'))
    )
    """
  end

  def down do
    execute "ALTER TABLE ctps.proficiencies DROP CONSTRAINT proficiencies_equipment_id_required"

    execute """
    ALTER TABLE ctps.proficiencies
    ADD CONSTRAINT proficiencies_equipment_id_required
    CHECK (
      (kind IN ('weapon','armor','tool') AND equipment_id IS NOT NULL)
      OR
      (kind NOT IN ('weapon','armor','tool'))
    )
    """

    alter table("equipments", prefix: "ctps") do
      modify :sub_kind, :string, null: false
    end

    # Restore placeholder equipments. Lossy — original IDs are gone, and
    # proficiencies previously linking to them stay severed (equipment_id
    # was already nulled by migration 20261127000003).
    execute """
    INSERT INTO ctps.equipments (name, kind, sub_kind, inserted_at, updated_at) VALUES
      ('Instrumento Musical', 'tool', 'Instrumentos Musicais', now(), now()),
      ('Ferramentas de Artesão', 'tool', 'Ferramentas de Artesão', now(), now())
    """

    execute """
    UPDATE ctps.proficiencies
    SET kind = 'musical_instrument'
    WHERE name = 'Instrumento Musical' AND kind = 'musical_instrument_category'
    """
  end
end
