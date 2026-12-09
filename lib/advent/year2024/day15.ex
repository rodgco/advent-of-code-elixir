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

  @doc """
  Same, in the warehouse where every tile except the robot is twice as wide.
  """
  def part2(input) do
    input
    |> parse_wide_input()
    |> run_wide()
  end

  defp parse_wide_input(input) do
    [map, moves] = String.split(input, "\n\n", parts: 2)

    {cells, robot} =
      map
      |> String.split("\n", trim: true)
      |> Enum.with_index()
      |> Enum.reduce({%{}, nil}, fn {row, y}, {cells, robot} ->
        row
        |> String.codepoints()
        |> Enum.with_index()
        |> Enum.reduce({cells, robot}, fn {cell, x}, {cells, robot} ->
          {cells, robot} =
            case cell do
              "#" -> {Map.put(cells, {2 * x, y}, "#") |> Map.put({2 * x + 1, y}, "#"), robot}
              "O" -> {Map.put(cells, {2 * x, y}, "[") |> Map.put({2 * x + 1, y}, "]"), robot}
              "@" -> {cells, {2 * x, y}}
              "." -> {cells, robot}
            end

          {cells, robot}
        end)
      end)

    walls = for {position, "#"} <- cells, into: MapSet.new(), do: position

    boxes =
      for {{x, y}, "["} <- cells, into: MapSet.new(), do: {x, y}

    {%{walls: walls, boxes: boxes, robot: robot},
     moves |> String.replace("\n", "") |> String.to_charlist()}
  end

  defp run_wide({grid, moves}), do: run_wide(grid, moves)

  defp run_wide(grid, []), do: checksum(grid.boxes)

  defp run_wide(grid, [move | moves]), do: run_wide(push_wide(grid, move), moves)

  defp push_wide(%{walls: walls, boxes: boxes, robot: robot} = grid, move) do
    direction = direction(move)
    target = add(robot, direction)

    cond do
      MapSet.member?(walls, target) ->
        grid

      not MapSet.member?(boxes, target) and not MapSet.member?(boxes, add(target, {-1, 0})) ->
        %{grid | robot: target}

      true ->
        case plan(walls, boxes, target, direction) do
          :blocked ->
            grid

          {:ok, moving} ->
            boxes = Enum.reduce(moving, boxes, fn box, boxes -> MapSet.delete(boxes, box) end)

            boxes =
              Enum.reduce(moving, boxes, fn box, boxes ->
                MapSet.put(boxes, add(box, direction))
              end)

            %{grid | boxes: boxes, robot: target}
        end
    end
  end

  # Which boxes have to shift for the cell in front of the robot to be free.
  defp plan(walls, boxes, cells, direction) do
    check(walls, boxes, List.wrap(cells), direction, MapSet.new())
  end

  defp check(_walls, _boxes, [], _direction, moving), do: {:ok, moving}

  defp check(walls, boxes, [cell | rest], direction, moving) do
    cond do
      MapSet.member?(walls, cell) ->
        :blocked

      box = box_at(boxes, cell) ->
        if MapSet.member?(moving, box) do
          check(walls, boxes, rest, direction, moving)
        else
          moving = MapSet.put(moving, box)
          {x, y} = box
          {dx, dy} = direction

          check(walls, boxes, [{x + dx, y + dy}, {x + 1 + dx, y + dy} | rest], direction, moving)
        end

      true ->
        check(walls, boxes, rest, direction, moving)
    end
  end

  defp box_at(boxes, {x, y}) do
    cond do
      MapSet.member?(boxes, {x, y}) -> {x, y}
      MapSet.member?(boxes, {x - 1, y}) -> {x - 1, y}
      true -> nil
    end
  end

  defp checksum(boxes) do
    boxes |> Enum.map(fn {x, y} -> 100 * y + x end) |> Enum.sum()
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
