defmodule Advent.Year2023.Day21 do
  alias AocKit.Parse

  @doc """
  Garden plots reachable in exactly 64 steps.
  """
  def part1(input), do: reachable(input, 64)

  @doc false
  def reachable(input, steps) do
    input |> parse_input() |> count(:bounded, steps)
  end

  defp count(grid, mode, steps) do
    grid
    |> distances(grid.start, mode, steps)
    |> Enum.count(fn {_position, distance} -> rem(steps - distance, 2) == 0 end)
  end

  # Breadth first search over the grid; in `:repeating` mode positions are
  # absolute, so every copy of the map counts as a different plot.
  defp distances(grid, start, mode, steps) do
    walk(grid, [{start, 0}], %{start => 0}, mode, steps)
  end

  defp walk(_grid, [], distances, _mode, _steps), do: distances

  defp walk(grid, [{position, distance} | pending], distances, mode, steps) do
    if distance == steps do
      walk(grid, pending, distances, mode, steps)
    else
      next =
        position
        |> neighbours()
        |> Enum.reject(fn neighbour ->
          Map.has_key?(distances, neighbour) or wall?(grid, neighbour, mode)
        end)

      distances = Enum.reduce(next, distances, &Map.put(&2, &1, distance + 1))
      walk(grid, pending ++ Enum.map(next, &{&1, distance + 1}), distances, mode, steps)
    end
  end

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  defp wall?(_grid, {x, y}, :bounded) when x < 0 or y < 0, do: true

  defp wall?(grid, {x, y}, :bounded),
    do: x >= grid.width or y >= grid.height or wall?(grid, {x, y}, :repeating)

  defp wall?(grid, {x, y}, :repeating) do
    MapSet.member?(grid.walls, {Integer.mod(x, grid.width), Integer.mod(y, grid.height)})
  end

  @doc false
  def parse_input(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.codepoints/1)

    walls =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          cell == "#",
          into: MapSet.new(),
          do: {x, y}

    start =
      Enum.find_value(
        Enum.with_index(rows),
        fn {row, y} ->
          Enum.find_value(Enum.with_index(row), fn {cell, x} -> if cell == "S", do: {x, y} end)
        end
      )

    %{width: rows |> hd() |> length(), height: length(rows), walls: walls, start: start}
  end

  @doc """
  Plots reachable after 26501365 steps, extrapolated from the repeating grid.

  The reachable count grows quadratically for step counts of the same parity
  that are far enough away, so three samples fix the curve.
  """
  def part2(input) do
    grid = parse_input(input)
    size = grid.width
    half = div(size - 1, 2)
    target = 26_501_365

    [first, second, third] = for k <- 0..2, do: count(grid, :repeating, half + k * size)

    n = div(target - half, size)
    first + n * (second - first) + div(n * (n - 1), 2) * (third - 2 * second + first)
  end
end
