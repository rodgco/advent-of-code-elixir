defmodule Advent.Year2024.Day10 do
  alias AocKit.Parse

  @doc """
  Sums the scores of all trailheads.
  """
  def part1(input) do
    grid = parse_input(input)

    trailheads(grid)
    |> Enum.map(fn position -> position |> peaks(grid) |> MapSet.new() |> MapSet.size() end)
    |> Enum.sum()
  end

  @doc """
  Sums the ratings of all trailheads: the number of distinct trails from each.
  """
  def part2(input) do
    grid = parse_input(input)

    trailheads(grid)
    |> Enum.map(fn position -> position |> peaks(grid) |> length() end)
    |> Enum.sum()
  end

  defp trailheads(grid) do
    for {position, 0} <- grid, do: position
  end

  # Every peak reachable by walking uphill one step at a time.
  defp peaks(position, grid) do
    case Map.fetch!(grid, position) do
      9 ->
        [position]

      height ->
        position
        |> neighbours()
        |> Enum.filter(&(Map.get(grid, &1) == height + 1))
        |> Enum.flat_map(&peaks(&1, grid))
    end
  end

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  defp parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> String.codepoints()
      |> Enum.with_index()
      |> Enum.reject(fn {height, _x} -> height == "." end)
      |> Enum.map(fn {height, x} -> {{x, y}, String.to_integer(height)} end)
    end)
    |> Map.new()
  end
end
