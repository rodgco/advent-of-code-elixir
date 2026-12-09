defmodule Advent.Year2023.Day09 do
  @doc """
  Sum of the extrapolated next value of every history.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn history -> extrapolate(history) |> elem(1) end)
    |> Enum.sum()
  end

  @doc """
  Sum of the extrapolated previous value of every history.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(fn history -> extrapolate(history) |> elem(0) end)
    |> Enum.sum()
  end

  # Returns the previous and next value of the history.
  defp extrapolate(history) do
    if Enum.all?(history, &(&1 == 0)) do
      {0, 0}
    else
      {before, after_last} = history |> differences() |> extrapolate()
      {hd(history) - before, List.last(history) + after_last}
    end
  end

  defp differences(history) do
    history
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [first, second] -> second - first end)
  end

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      line |> String.split(" ", trim: true) |> Enum.map(&String.to_integer/1)
    end)
  end
end
