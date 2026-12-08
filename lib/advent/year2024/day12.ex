defmodule Advent.Year2024.Day12 do
  @doc """
  Sums area times perimeter over all regions.
  """
  def part1(input) do
    grid = parse_input(input)

    regions(grid)
    |> Enum.map(fn region -> length(region) * perimeter(grid, region) end)
    |> Enum.sum()
  end

  def part2(input) do
    input
  end

  defp perimeter(grid, region) do
    region
    |> Enum.map(fn position ->
      position
      |> neighbours()
      |> Enum.count(fn neighbour ->
        Map.get(grid, neighbour) != Map.fetch!(grid, position)
      end)
    end)
    |> Enum.sum()
  end

  defp regions(grid) do
    {regions, _seen} =
      Enum.reduce(Map.keys(grid) |> Enum.sort(), {[], MapSet.new()}, fn position,
                                                                        {regions, seen} ->
        if MapSet.member?(seen, position) do
          {regions, seen}
        else
          region = flood(grid, [position], MapSet.new())
          {[MapSet.to_list(region) | regions], MapSet.union(seen, region)}
        end
      end)

    regions
  end

  defp flood(_grid, [], region), do: region

  defp flood(grid, [position | pending], region) do
    if MapSet.member?(region, position) do
      flood(grid, pending, region)
    else
      plot = Map.fetch!(grid, position)

      neighbours =
        position
        |> neighbours()
        |> Enum.filter(&(Map.get(grid, &1) == plot))

      flood(grid, neighbours ++ pending, MapSet.put(region, position))
    end
  end

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> String.codepoints()
      |> Enum.with_index()
      |> Enum.map(fn {plot, x} -> {{x, y}, plot} end)
    end)
    |> Map.new()
  end
end
