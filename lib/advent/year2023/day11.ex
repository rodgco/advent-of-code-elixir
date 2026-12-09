defmodule Advent.Year2023.Day11 do
  alias AocKit.Parse

  @doc """
  Sum of the distances between every pair of galaxies with the map expanded
  twice.
  """
  def part1(input), do: total_distance(input, 2)

  @doc """
  Same, with the empty rows and columns a million times bigger.
  """
  def part2(input), do: total_distance(input, 1_000_000)

  @doc false
  def total_distance(input, expansion) do
    {galaxies, empty_rows, empty_columns} = parse_input(input)

    galaxies
    |> pairs()
    |> Enum.map(fn {first, second} ->
      distance(first, second, empty_rows, empty_columns, expansion)
    end)
    |> Enum.sum()
  end

  defp distance({x1, y1}, {x2, y2}, empty_rows, empty_columns, expansion) do
    rows = count_between(empty_rows, y1, y2)
    columns = count_between(empty_columns, x1, x2)

    abs(x2 - x1) + abs(y2 - y1) + (expansion - 1) * (rows + columns)
  end

  defp count_between(empties, first, second) do
    {low, high} = {min(first, second), max(first, second)}
    Enum.count(empties, &(&1 > low and &1 < high))
  end

  defp pairs([]), do: []
  defp pairs([first | rest]), do: Enum.map(rest, &{first, &1}) ++ pairs(rest)

  @doc false
  def parse_input(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.codepoints/1)
    height = length(rows)
    width = rows |> hd() |> length()

    galaxies =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          cell == "#",
          do: {x, y}

    occupied_rows = MapSet.new(galaxies, fn {_x, y} -> y end)
    occupied_columns = MapSet.new(galaxies, fn {x, _y} -> x end)

    empty_rows = Enum.reject(0..(height - 1), &MapSet.member?(occupied_rows, &1))
    empty_columns = Enum.reject(0..(width - 1), &MapSet.member?(occupied_columns, &1))

    {galaxies, empty_rows, empty_columns}
  end
end
