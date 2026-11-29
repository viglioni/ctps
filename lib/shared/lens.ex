defmodule Shared.Lens do
  import Shared.Monad

  def from_list(list) do
    fmap(list, &getter/1)
  end

  def getM(obj, path) do
    path
    |> from_list()
    |> Enum.reduce(obj, fn getter_fn, acc -> getter_fn.(acc) end)
    |> lift_nilable("path not found: #{inspect(path)}")
  rescue
    e -> left(e)
  end

  def get_or(obj, path, default) do
    obj
    |> getM(path)
    |> get_or_else(default)
  end

  defp getter(key) when is_atom(key) do
    &get_in(&1, [Access.key(key)])
  end

  defp getter(key) when is_integer(key) do
    &Enum.at(&1, key)
  end
end
