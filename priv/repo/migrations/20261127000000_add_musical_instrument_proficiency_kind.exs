defmodule Ctps.Repo.Migrations.AddMusicalInstrumentProficiencyKind do
  use Ecto.Migration

  @disable_ddl_transaction true

  def up do
    execute "ALTER TYPE ctps.proficiency_kind ADD VALUE IF NOT EXISTS 'musical_instrument'"
  end

  def down do
    raise Ecto.MigrationError,
      message:
        "Postgres does not support removing enum values. " <>
          "Rollback by dropping and recreating ctps.proficiency_kind manually."
  end
end
