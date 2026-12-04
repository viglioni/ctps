defmodule Ctps.Repo.Migrations.AddMusicalInstrumentKinds do
  use Ecto.Migration

  @disable_ddl_transaction true

  def up do
    execute "ALTER TYPE ctps.equipment_kind ADD VALUE IF NOT EXISTS 'musical_instrument'"

    execute """
    ALTER TYPE ctps.proficiency_kind ADD VALUE IF NOT EXISTS 'musical_instrument_category'
    """
  end

  def down do
    raise Ecto.MigrationError,
      message:
        "Postgres does not support removing enum values. " <>
          "Rollback by dropping and recreating the enum types manually."
  end
end
