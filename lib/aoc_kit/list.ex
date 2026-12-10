defmodule AocKit.List do
  @moduledoc """
  List helpers that puzzles reach for but `Enum` does not name.

  This module deliberately does not alias itself anywhere, because aliasing it
  would shadow Elixir's own `List`.
  """

  @doc """
  The element in the middle of a list (the lower one for even lengths).

      iex> AocKit.List.middle([1, 2, 3])
      2

      iex> AocKit.List.middle([1, 2, 3, 4])
      3

      iex> AocKit.List.middle([7])
      7

      iex> AocKit.List.middle([])
      nil
  """
  @spec middle([term()]) :: term() | nil
  def middle([]), do: nil
  def middle(list) when is_list(list), do: Enum.at(list, div(length(list), 2))

  @doc """
  Splits a list before the first element equal to `value`.

  Returns `{before, [value | after]}` when it is found, or `{list, []}` when it
  is not.

      iex> AocKit.List.split_once([1, 2, 0, 3], 0)
      {[1, 2], [0, 3]}

      iex> AocKit.List.split_once([1, 2], 9)
      {[1, 2], []}
  """
  @spec split_once([term()], term()) :: {[term()], [term()]}
  def split_once(list, value) do
    case Enum.split_while(list, &(&1 != value)) do
      {before, []} -> {before, []}
      {before, rest} -> {before, rest}
    end
  end
end
