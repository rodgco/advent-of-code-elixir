defmodule Advent.Year2024.Day20 do
  alias AocKit.Parse

  @doc """
  Counts the cheats of up to 2 picoseconds that save at least 100.
  """
  def part1(input) do
    input
    |> solve(2, 100)
  end

  @doc """
  Counts the cheats of up to 20 picoseconds that save at least 100.
  """
  def part2(input) do
    input
    |> solve(20, 100)
  end

  @doc false
  def solve(input, radius, minimum_saving) do
    {grid, start, finish} = parse_input(input)

    from_start = distances(grid, start)
    from_finish = distances(grid, finish)
    best = Map.fetch!(from_start, finish)

    from_start
    |> Enum.flat_map(fn {position, first} ->
      neighbourhood(position, radius)
      |> Enum.map(fn {other, distance} ->
        case Map.fetch(from_finish, other) do
          {:ok, last} -> best - (first + distance + last) >= minimum_saving
          :error -> false
        end
      end)
    end)
    |> Enum.count(& &1)
  end

  # All track cells within `radius` steps, with the distance to each.
  defp neighbourhood({x, y}, radius) do
    for dx <- -radius..radius,
        dy <- -radius..radius,
        distance = abs(dx) + abs(dy),
        distance in 1..radius,
        do: {{x + dx, y + dy}, distance}
  end

  defp distances(grid, start) do
    walk(grid, [{start, 0}], %{start => 0})
  end

  defp walk(_grid, [], distances), do: distances

  defp walk(grid, [{position, steps} | pending], distances) do
    next =
      position
      |> neighbours()
      |> Enum.filter(fn neighbour ->
        MapSet.member?(grid, neighbour) and not Map.has_key?(distances, neighbour)
      end)

    distances = Enum.reduce(next, distances, &Map.put(&2, &1, steps + 1))
    walk(grid, pending ++ Enum.map(next, &{&1, steps + 1}), distances)
  end

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  defp parse_input(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.codepoints/1)

    track =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          cell != "#",
          into: MapSet.new(),
          do: {x, y}

    {track, find(rows, "S"), find(rows, "E")}
  end

  defp find(rows, cell) do
    rows
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> Enum.with_index()
      |> Enum.filter(fn {c, _} -> c == cell end)
      |> Enum.map(fn {_, x} -> {x, y} end)
    end)
    |> hd()
  end
end
