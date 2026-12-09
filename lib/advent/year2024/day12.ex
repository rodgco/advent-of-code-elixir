defmodule Advent.Year2024.Day12 do
  alias AocKit.Parse

  @doc """
  Sums area times perimeter over all regions.
  """
  def part1(input) do
    grid = parse_input(input)

    regions(grid)
    |> Enum.map(fn region -> length(region) * perimeter(grid, region) end)
    |> Enum.sum()
  end

  @doc """
  Sums area times the number of straight fence sides over all regions.
  """
  def part2(input) do
    grid = parse_input(input)

    regions(grid)
    |> Enum.map(fn region -> length(region) * sides(grid, region) end)
    |> Enum.sum()
  end

  # Fence pieces are grouped by the line they sit on, and each unbroken run of
  # pieces along that line counts as a single side.
  defp sides(_grid, region) do
    cells = MapSet.new(region)

    fences =
      for {x, y} <- region,
          {direction, neighbour} <- [
            {:north, {x, y - 1}},
            {:south, {x, y + 1}},
            {:west, {x - 1, y}},
            {:east, {x + 1, y}}
          ],
          not MapSet.member?(cells, neighbour),
          do: {direction, x, y}

    fences
    |> Enum.group_by(
      fn {direction, x, y} -> {direction, line(direction, x, y)} end,
      fn {direction, x, y} -> along(direction, x, y) end
    )
    |> Enum.map(fn {_line, positions} -> runs(positions) end)
    |> Enum.sum()
  end

  defp line(:north, _x, y), do: y
  defp line(:south, _x, y), do: y
  defp line(:east, x, _y), do: x
  defp line(:west, x, _y), do: x

  defp along(:north, x, _y), do: x
  defp along(:south, x, _y), do: x
  defp along(:east, _x, y), do: y
  defp along(:west, _x, y), do: y

  defp runs(positions) do
    positions
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.count(fn [first, second] -> second != first + 1 end)
    |> Kernel.+(1)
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
    |> Parse.lines()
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
