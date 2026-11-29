defmodule Ctps.Repo.Migrations.CreateClassProficiencies do
  use Ecto.Migration

  def change do
    create table(:class_proficiencies, prefix: "ctps", primary_key: false) do
      add :class_slug,
          references(:classes,
            prefix: "ctps",
            column: :slug,
            type: :string,
            on_delete: :delete_all
          ),
          primary_key: true,
          null: false

      add :proficiency_id,
          references(:proficiencies, prefix: "ctps", on_delete: :restrict),
          primary_key: true,
          null: false

      add :quantity, :integer, null: false, default: 1
      add :pick, :boolean, null: false, default: false
    end

    create constraint(:class_proficiencies, :quantity_positive,
             check: "quantity >= 1",
             prefix: "ctps"
           )

    execute """
    INSERT INTO ctps.class_proficiencies (class_slug, proficiency_id, quantity, pick) VALUES
      ('bard',  (SELECT id FROM ctps.proficiencies WHERE name = 'Instrumento Musical'), 3, false),
      ('druid', (SELECT id FROM ctps.proficiencies WHERE name = 'Kit de Herbalismo'),    1, false),
      ('rogue', (SELECT id FROM ctps.proficiencies WHERE name = 'Ferramentas de Ladrão'), 1, false),
      ('monk',  (SELECT id FROM ctps.proficiencies WHERE name = 'Ferramentas de Artesão'), 1, true),
      ('monk',  (SELECT id FROM ctps.proficiencies WHERE name = 'Instrumento Musical'),   1, true)
    """
  end
end
