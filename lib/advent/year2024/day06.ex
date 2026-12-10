defmodule Advent.Year2024.Day06 do
  alias AocKit.Grid

  @doc """
  Tiles the guard visits before walking off the map.
  """
  def part1(input) do
    grid = Grid.parse(input)
    {visited, _looping?} = walk(grid, Grid.find(grid, "^"), nil)

    MapSet.size(visited)
  end

  @doc """
  Obstructions that trap the guard in a loop, tried only on its own route.
  """
  def part2(input) do
    grid = Grid.parse(input)
    start = Grid.find(grid, "^")
    {visited, _looping?} = walk(grid, start, nil)

    visited
    |> Enum.reject(&(&1 == start))
    |> Enum.count(fn obstruction -> grid |> walk(start, obstruction) |> elem(1) end)
  end

  # Walks until the guard leaves the map or repeats a position and direction.
  defp walk(grid, start, obstruction) do
    step(grid, {start, :north}, MapSet.new(), MapSet.new(), obstruction)
  end

  defp step(grid, {position, direction}, visited, seen, obstruction) do
    if MapSet.member?(seen, {position, direction}) do
      {visited, true}
    else
      visited = MapSet.put(visited, position)
      seen = MapSet.put(seen, {position, direction})
      ahead = Grid.move(position, direction)

      cond do
        not Grid.within?(grid, ahead) ->
          {visited, false}

        ahead == obstruction or Grid.at(grid, ahead) == "#" ->
          step(grid, {position, Grid.turn_right(direction)}, visited, seen, obstruction)

        true ->
          step(grid, {ahead, direction}, visited, seen, obstruction)
      end
    end
  end
end
