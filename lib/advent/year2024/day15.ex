defmodule Advent.Year2024.Day15 do
  @doc """
  Sums the GPS coordinates of every box after the robot has moved.
  """
  def part1(input) do
    {grid, moves} = parse_input(input)

    grid
    |> run(moves)
    |> checksum("O")
  end

  def part2(input) do
    input
  end

  defp run(grid, []), do: grid

  defp run(grid, [move | moves]) do
    run(push(grid, move), moves)
  end

  defp push(%{robot: robot, cells: _cells} = grid, move) do
    direction = direction(move)
    target = add(robot, direction)

    case Map.get(grid.cells, target) do
      "#" ->
        grid

      nil ->
        %{grid | robot: target}

      "O" ->
        case free_spot(grid.cells, target, direction) do
          nil ->
            grid

          free ->
            cells =
              grid.cells
              |> Map.delete(target)
              |> Map.put(free, "O")

            %{grid | cells: cells, robot: target}
        end
    end
  end

  # The first empty tile after a line of boxes, if the line can be pushed.
  defp free_spot(cells, position, direction) do
    next = add(position, direction)

    case Map.get(cells, next) do
      "#" -> nil
      nil -> next
      "O" -> free_spot(cells, next, direction)
    end
  end

  defp checksum(grid, box) do
    for {position, cell} <- grid.cells, cell == box do
      position |> then(fn {x, y} -> 100 * y + x end)
    end
    |> Enum.sum()
  end

  defp add({x, y}, {dx, dy}), do: {x + dx, y + dy}

  defp direction(?>), do: {1, 0}
  defp direction(?<), do: {-1, 0}
  defp direction(?^), do: {0, -1}
  defp direction(?v), do: {0, 1}

  @doc false
  def parse_input(input) do
    [map, moves] = String.split(input, "\n\n", parts: 2)

    cells =
      map
      |> String.split("\n", trim: true)
      |> Enum.with_index()
      |> Enum.flat_map(fn {row, y} ->
        row
        |> String.codepoints()
        |> Enum.with_index()
        |> Enum.flat_map(fn
          {"#", x} -> [{{x, y}, "#"}]
          {"O", x} -> [{{x, y}, "O"}]
          {"@", x} -> [{{x, y}, nil}]
          {".", _x} -> []
        end)
      end)
      |> Map.new()

    robot = find_robot(map)

    {%{cells: cells, robot: robot}, moves |> String.replace("\n", "") |> String.to_charlist()}
  end

  defp find_robot(map) do
    {x, y} =
      map
      |> String.split("\n", trim: true)
      |> Enum.with_index()
      |> Enum.flat_map(fn {row, y} ->
        row
        |> String.codepoints()
        |> Enum.with_index()
        |> Enum.filter(fn {c, _} -> c == "@" end)
        |> Enum.map(fn {_, x} -> {x, y} end)
      end)
      |> hd()

    {x, y}
  end
end
