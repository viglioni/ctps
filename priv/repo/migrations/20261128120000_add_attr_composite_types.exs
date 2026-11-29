defmodule Ctps.Repo.Migrations.AddAttrCompositeTypes do
  use Ecto.Migration

  def up do
    execute "CREATE TYPE ctps.attr_pair AS (one ctps.attr, two ctps.attr)"

    execute """
    CREATE TYPE ctps.attr_triple AS (one ctps.attr, two ctps.attr, three ctps.attr)
    """

    execute "ALTER TABLE ctps.classes ADD COLUMN saves ctps.attr_pair"

    execute """
    UPDATE ctps.classes
    SET saves = ROW(
      saving_throw[1]::ctps.attr,
      saving_throw[2]::ctps.attr
    )::ctps.attr_pair
    """

    execute "ALTER TABLE ctps.classes ALTER COLUMN saves SET NOT NULL"
    execute "ALTER TABLE ctps.classes DROP COLUMN saving_throw"

    execute "ALTER TABLE ctps.backgrounds ADD COLUMN attrs ctps.attr_triple"

    execute """
    UPDATE ctps.backgrounds
    SET attrs = ROW(attr_one, attr_two, attr_three)::ctps.attr_triple
    """

    execute "ALTER TABLE ctps.backgrounds ALTER COLUMN attrs SET NOT NULL"
    execute "ALTER TABLE ctps.backgrounds DROP COLUMN attr_one"
    execute "ALTER TABLE ctps.backgrounds DROP COLUMN attr_two"
    execute "ALTER TABLE ctps.backgrounds DROP COLUMN attr_three"
  end

  def down do
    execute "ALTER TABLE ctps.backgrounds ADD COLUMN attr_one ctps.attr"
    execute "ALTER TABLE ctps.backgrounds ADD COLUMN attr_two ctps.attr"
    execute "ALTER TABLE ctps.backgrounds ADD COLUMN attr_three ctps.attr"

    execute """
    UPDATE ctps.backgrounds
    SET attr_one   = (attrs).one,
        attr_two   = (attrs).two,
        attr_three = (attrs).three
    """

    execute "ALTER TABLE ctps.backgrounds ALTER COLUMN attr_one SET NOT NULL"
    execute "ALTER TABLE ctps.backgrounds ALTER COLUMN attr_two SET NOT NULL"
    execute "ALTER TABLE ctps.backgrounds ALTER COLUMN attr_three SET NOT NULL"
    execute "ALTER TABLE ctps.backgrounds DROP COLUMN attrs"

    execute "ALTER TABLE ctps.classes ADD COLUMN saving_throw varchar[]"

    execute """
    UPDATE ctps.classes
    SET saving_throw = ARRAY[(saves).one::text, (saves).two::text]::varchar[]
    """

    execute "ALTER TABLE ctps.classes ALTER COLUMN saving_throw SET NOT NULL"
    execute "ALTER TABLE ctps.classes DROP COLUMN saves"

    execute "DROP TYPE ctps.attr_triple"
    execute "DROP TYPE ctps.attr_pair"
  end
end
