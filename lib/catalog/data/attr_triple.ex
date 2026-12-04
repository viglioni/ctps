defmodule Catalog.Data.AttrTriple do
  @moduledoc """
  Ecto type + struct for the Postgres composite `ctps.attr_triple`.

  Elixir representation is a struct `%AttrTriple{one: :int, two: :wis, three: :cha}`.
  Postgres composite values round-trip as three-tuples of strings.
  """
  @behaviour Ecto.Type
  @attrs Ctps.attributes()

  defstruct [:one, :two, :three]
  @type t :: %__MODULE__{one: atom(), two: atom(), three: atom()}

  @impl true
  def type, do: :map

  @impl true
  def cast(%__MODULE__{} = v), do: {:ok, v}

  def cast(%{"one" => a, "two" => b, "three" => c}), do: build(a, b, c)
  def cast(%{one: a, two: b, three: c}), do: build(a, b, c)
  def cast({a, b, c}), do: build(a, b, c)
  def cast(_), do: :error

  @impl true
  def load({a, b, c}) when is_binary(a) and is_binary(b) and is_binary(c), do: build(a, b, c)
  def load(_), do: :error

  @impl true
  def dump(%__MODULE__{one: a, two: b, three: c})
      when is_atom(a) and is_atom(b) and is_atom(c),
      do: {:ok, {to_string(a), to_string(b), to_string(c)}}

  def dump(_), do: :error

  @impl true
  def equal?(a, b), do: a == b

  @impl true
  def embed_as(_), do: :self

  @spec to_list(t()) :: [atom()]
  def to_list(%__MODULE__{one: a, two: b, three: c}), do: [a, b, c]

  defp build(a, b, c) do
    with {:ok, one} <- to_attr(a),
         {:ok, two} <- to_attr(b),
         {:ok, three} <- to_attr(c) do
      {:ok, %__MODULE__{one: one, two: two, three: three}}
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
