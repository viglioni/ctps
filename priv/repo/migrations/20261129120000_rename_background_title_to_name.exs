defmodule Ctps.Repo.Migrations.RenameBackgroundTitleToName do
  use Ecto.Migration

  def change do
    rename table("backgrounds", prefix: "ctps"), :title, to: :name
  end
end
