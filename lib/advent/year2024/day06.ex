defmodule Advent.Year2024.Day06 do
  alias AocKit.Parse

  def part1(input) do
    map = get_plane(input)
    pos = Plane.find(map, "^")

    guard =
      %Walker{
        position: pos,
        direction: :N,
        hist: %{},
        fun: fn
          {:init, guard} ->
            guard
            |> Map.update(:hist, %{}, fn current ->
              Map.update(current, pos, 1, &(&1 + 1))
            end)

          {:walk, guard} ->
            {x, y} = next_step(guard)

            case Plane.at(map, x, y) do
              "#" ->
                %Walker{guard | direction: rotate(guard)}

              _ ->
                %{hist: hist} = guard
                hist = Map.update(hist, {x, y}, 1, &(&1 + 1))

                %Walker{guard | position: {x, y}, hist: hist}
            end

          {:end, guard} ->
            if going_out_of_bounds?(guard, map), do: {:ok, map_size(guard.hist)}, else: :nok
        end
      }

    Walker.walk(guard)
  end

  def part2(input) do
    {_width, _height, _walls, start} = grid = parse_grid(input)

    grid
    |> guard_path(start)
    |> Enum.uniq()
    |> Enum.count(fn candidate -> candidate != start and loops?(grid, start, candidate) end)
  end

  # Only positions the guard already visits can host a useful new obstruction.
  defp guard_path(grid, start) do
    walk(grid, start, :N, MapSet.new(), [])
  end

  defp walk(grid, position, direction, seen, path) do
    if MapSet.member?(seen, {position, direction}) do
      Enum.reverse(path)
    else
      seen = MapSet.put(seen, {position, direction})
      path = [position | path]
      ahead = move(position, direction)

      cond do
        not inside?(grid, ahead) -> Enum.reverse(path)
        wall?(grid, ahead) -> walk(grid, position, turn(direction), seen, path)
        true -> walk(grid, ahead, direction, seen, path)
      end
    end
  end

  # Walking with one extra obstruction: the guard is stuck in a loop exactly
  # when the same position and direction comes up twice.
  defp loops?(grid, position, obstruction) do
    loop?(grid, position, :N, obstruction, MapSet.new())
  end

  defp loop?(grid, position, direction, obstruction, seen) do
    cond do
      MapSet.member?(seen, {position, direction}) ->
        true

      true ->
        ahead = move(position, direction)

        cond do
          not inside?(grid, ahead) ->
            false

          ahead == obstruction or wall?(grid, ahead) ->
            loop?(
              grid,
              position,
              turn(direction),
              obstruction,
              MapSet.put(seen, {position, direction})
            )

          true ->
            loop?(grid, ahead, direction, obstruction, MapSet.put(seen, {position, direction}))
        end
    end
  end

  defp move({x, y}, :N), do: {x, y - 1}
  defp move({x, y}, :E), do: {x + 1, y}
  defp move({x, y}, :S), do: {x, y + 1}
  defp move({x, y}, :W), do: {x - 1, y}

  defp turn(:N), do: :E
  defp turn(:E), do: :S
  defp turn(:S), do: :W
  defp turn(:W), do: :N

  defp inside?({width, height, _walls, _start}, {x, y}),
    do: x >= 0 and x < width and y >= 0 and y < height

  defp wall?({_width, _height, walls, _start}, position), do: MapSet.member?(walls, position)

  defp parse_grid(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.codepoints/1)
    height = length(rows)
    width = rows |> hd() |> length()

    cells =
      for {row, y} <- Enum.with_index(rows), {cell, x} <- Enum.with_index(row), do: {cell, {x, y}}

    walls = for {"#", position} <- cells, into: MapSet.new(), do: position
    [start] = for {"^", position} <- cells, do: position

    {width, height, walls, start}
  end

  defp rotate(%{direction: direction}) do
    case direction do
      :N -> :E
      :E -> :S
      :S -> :W
      :W -> :N
    end
  end

  defp next_step(%{position: {x, y}, direction: direction}) do
    case direction do
      :N -> {x, y - 1}
      :E -> {x + 1, y}
      :S -> {x, y + 1}
      :W -> {x - 1, y}
    end
  end

  def going_out_of_bounds?(%{direction: d, position: {x, y}}, %{width: w, height: h}) do
    cond do
      {:N, 0} === {d, y} -> true
      {:E, h - 1} === {d, x} -> true
      {:S, w - 1} === {d, y} -> true
      {:W, 0} === {d, x} -> true
      true -> false
    end
  end

  defp get_plane(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line -> line |> String.codepoints() |> List.to_tuple() end)
    |> List.to_tuple()
    |> Plane.new()
  end
end
