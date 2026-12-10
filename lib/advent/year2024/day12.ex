defmodule Advent.Year2024.Day12 do
  alias AocKit.{Grid, Search}

  @doc """
  Sums area times perimeter over all regions.
  """
  def part1(input) do
    grid = Grid.parse(input)

    regions(grid)
    |> Enum.map(fn region -> MapSet.size(region) * perimeter(grid, region) end)
    |> Enum.sum()
  end

  @doc """
  Sums area times the number of straight fence sides over all regions.
  """
  def part2(input) do
    grid = Grid.parse(input)

    regions(grid)
    |> Enum.map(fn region -> MapSet.size(region) * sides(grid, region) end)
    |> Enum.sum()
  end

  # Two plots belong to the same region when they touch and grow the same plant.
  defp regions(grid) do
    Search.components(Grid.positions(grid), fn position ->
      plot = Grid.at(grid, position)
      grid |> Grid.neighbours(position) |> Enum.filter(&(Grid.at(grid, &1) == plot))
    end)
  end

  defp perimeter(grid, region) do
    region
    |> Enum.map(fn position ->
      neighbours = Grid.neighbours(grid, position)

      # sides on the edge of the map do not have a grid neighbour
      4 - length(neighbours) +
        Enum.count(neighbours, &(not MapSet.member?(region, &1)))
    end)
    |> Enum.sum()
  end

  # Fence pieces are grouped by the line they sit on, and each unbroken run of
  # pieces along that line counts as a single side.
  defp sides(grid, region) do
    fences =
      for position <- region,
          direction <- [:north, :south, :west, :east],
          Grid.at(grid, Grid.move(position, direction)) != Grid.at(grid, position),
          {x, y} = position,
          do: {direction, x, y}

    fences
    |> Enum.group_by(
      fn {direction, x, y} -> {direction, line(direction, x, y)} end,
      fn {direction, x, y} -> along(direction, x, y) end
    )
    |> Enum.map(fn {_line, positions} -> runs(positions) end)
    |> Enum.sum()
  end

  defp runs(positions) do
    positions
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.count(fn [first, second] -> second != first + 1 end)
    |> Kernel.+(1)
  end

  # The fixed coordinate of the line a fence piece sits on, and its position
  # along that line.
  defp line(:north, _x, y), do: y
  defp line(:south, _x, y), do: y
  defp line(:east, x, _y), do: x
  defp line(:west, x, _y), do: x

  defp along(:north, x, _y), do: x
  defp along(:south, x, _y), do: x
  defp along(:east, _x, y), do: y
  defp along(:west, _x, y), do: y
end
