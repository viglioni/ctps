defmodule Catalog.Data.AttrPair do
  @moduledoc """
  Ecto type + struct for the Postgres composite `ctps.attr_pair`.

  Elixir representation is a struct `%AttrPair{one: :for, two: :con}`.
  Postgres composite values round-trip as two-tuples of strings.
  """
  @behaviour Ecto.Type
  @attrs Ctps.attributes()

  defstruct [:one, :two]
  @type t :: %__MODULE__{one: atom(), two: atom()}

  @impl true
  def type, do: :map

  @impl true
  def cast(%__MODULE__{} = v), do: {:ok, v}

  def cast(%{"one" => a, "two" => b}), do: build(a, b)
  def cast(%{one: a, two: b}), do: build(a, b)
  def cast({a, b}), do: build(a, b)
  def cast(_), do: :error

  @impl true
  def load({a, b}) when is_binary(a) and is_binary(b), do: build(a, b)
  def load(_), do: :error

  @impl true
  def dump(%__MODULE__{one: a, two: b}) when is_atom(a) and is_atom(b),
    do: {:ok, {to_string(a), to_string(b)}}

  def dump(_), do: :error

  @impl true
  def equal?(a, b), do: a == b

  @impl true
  def embed_as(_), do: :self

  @spec to_list(t()) :: [atom()]
  def to_list(%__MODULE__{one: a, two: b}), do: [a, b]

  defp build(a, b) do
    with {:ok, one} <- to_attr(a), {:ok, two} <- to_attr(b) do
      {:ok, %__MODULE__{one: one, two: two}}
    end
  end

  defp to_attr(v) when is_atom(v) and v in @attrs, do: {:ok, v}

  defp to_attr(v) when is_binary(v) do
    try do
      atom = String.to_existing_atom(v)
      if atom in @attrs, do: {:ok, atom}, else: :error
    rescue
      ArgumentError -> :error
    end
  end

  defp to_attr(_), do: :error
end
