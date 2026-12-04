defmodule Ctps do
  @moduledoc """
  Ctps keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  @attributes ~w(for dex con int wis cha)a

  def attributes, do: @attributes

  def attr_name(:for), do: "Força"
  def attr_name(:dex), do: "Destreza"
  def attr_name(:con), do: "Constituição"
  def attr_name(:int), do: "Inteligência"
  def attr_name(:wis), do: "Sabedoria"
  def attr_name(:cha), do: "Carisma"
end
