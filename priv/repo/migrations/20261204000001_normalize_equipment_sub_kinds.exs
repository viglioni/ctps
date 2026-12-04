defmodule Ctps.Repo.Migrations.NormalizeEquipmentSubKinds do
  use Ecto.Migration

  @mapping [
    {"Ferramentas de Artesão", "artisan_tools"},
    {"Kits e Outras Ferramentas", "toolkit"}
  ]

  def up do
    for {old, new} <- @mapping do
      execute "UPDATE ctps.equipments SET sub_kind = '#{new}' WHERE sub_kind = '#{old}'"
    end
  end

  def down do
    for {old, new} <- @mapping do
      execute "UPDATE ctps.equipments SET sub_kind = '#{old}' WHERE sub_kind = '#{new}'"
    end
  end
end
