defmodule Advent.Year2023.Day10 do
  alias AocKit.Parse

  @pipes %{
    "|" => [{0, -1}, {0, 1}],
    "-" => [{-1, 0}, {1, 0}],
    "L" => [{0, -1}, {1, 0}],
    "J" => [{0, -1}, {-1, 0}],
    "7" => [{0, 1}, {-1, 0}],
    "F" => [{0, 1}, {1, 0}]
  }

  @doc """
  Half the length of the pipe loop, which is the farthest distance.
  """
  def part1(input) do
    input
    |> loop()
    |> length()
    |> div(2)
  end

  @doc """
  Tiles inside the loop, from the area the loop encloses.
  """
  def part2(input) do
    path = loop(input)
    area = shoelace(path)

    area - div(length(path), 2) + 1
  end

  # Walks the loop, starting and ending at `S`.
  defp loop(input) do
    grid = parse_input(input)
    start = find(grid, "S")
    [first | _] = exits(grid, start)

    walk(grid, first, start, start, [start])
  end

  defp walk(grid, position, previous, start, path) do
    if position == start do
      Enum.reverse(path)
    else
      next =
        grid
        |> Map.fetch!(position)
        |> connections(position)
        |> Enum.find(&(&1 != previous))

      walk(grid, next, position, start, [position | path])
    end
  end

  defp exits(grid, position) do
    position
    |> neighbours()
    |> Enum.filter(fn neighbour ->
      case Map.get(grid, neighbour) do
        nil -> false
        cell -> position in connections(cell, neighbour)
      end
    end)
  end

  defp connections(cell, {x, y}) do
    case Map.fetch(@pipes, cell) do
      {:ok, directions} -> Enum.map(directions, fn {dx, dy} -> {x + dx, y + dy} end)
      :error -> []
    end
  end

  defp neighbours({x, y}), do: [{x, y - 1}, {x + 1, y}, {x, y + 1}, {x - 1, y}]

  # Twice the area of the polygon traced by the loop.
  defp shoelace(path) do
    points = path ++ [hd(path)]

    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [{x1, y1}, {x2, y2}] -> x1 * y2 - x2 * y1 end)
    |> Enum.sum()
    |> abs()
    |> div(2)
  end

  defp find(grid, cell) do
    grid |> Enum.find_value(fn {position, value} -> if value == cell, do: position end)
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> String.codepoints()
      |> Enum.with_index()
      |> Enum.map(fn {cell, x} -> {{x, y}, cell} end)
    end)
    |> Map.new()
  end
end
