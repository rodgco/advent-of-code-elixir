defmodule Advent.Year2026.Day06 do
  @doc """
  Returns the ID of the light in the middle of the grid.
  """
  def part1(input) do
    input
    |> parse_input()
    |> centre_light()
  end

  def part2(input) do
    input
  end

  # The lights form a square grid graph. Two corners are enough to place every
  # light: their distances give the coordinates, since a corner is at distance
  # `x + y` and a neighbouring corner at distance `(size - 1 - x) + y`.
  defp centre_light(adjacency) do
    size = adjacency |> map_size() |> :math.sqrt() |> round()
    middle = div(size - 1, 2)

    corner = corner(adjacency)
    from_corner = distances(adjacency, corner)

    opposite =
      from_corner
      |> Enum.filter(fn {light, distance} ->
        distance == size - 1 and degree(adjacency, light) == 2
      end)
      |> Enum.map(fn {light, _distance} -> light end)
      |> hd()

    from_opposite = distances(adjacency, opposite)

    Enum.find_value(adjacency, fn {light, _neighbours} ->
      first = from_corner[light]
      second = from_opposite[light]

      if div(first - second + size - 1, 2) == middle and
           div(first + second - (size - 1), 2) == middle,
         do: light
    end)
  end

  defp corner(adjacency) do
    adjacency
    |> Enum.find_value(fn {light, neighbours} -> if MapSet.size(neighbours) == 2, do: light end)
  end

  defp degree(adjacency, light), do: adjacency |> Map.fetch!(light) |> MapSet.size()

  defp distances(adjacency, start) do
    spread(adjacency, %{start => 0}, [start], 1)
  end

  defp spread(_adjacency, seen, [], _distance), do: seen

  defp spread(adjacency, seen, frontier, distance) do
    {seen, next} =
      Enum.reduce(frontier, {seen, []}, fn light, {seen, next} ->
        adjacency
        |> Map.fetch!(light)
        |> MapSet.to_list()
        |> Enum.reduce({seen, next}, fn neighbour, {seen, next} ->
          if Map.has_key?(seen, neighbour),
            do: {seen, next},
            else: {Map.put(seen, neighbour, distance), [neighbour | next]}
        end)
      end)

    spread(adjacency, seen, next, distance + 1)
  end

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, adjacency ->
      [from, to] = String.split(line, "-")
      light = String.to_integer(from)

      to
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> Enum.reduce(adjacency, fn neighbour, adjacency ->
        adjacency
        |> Map.update(light, MapSet.new([neighbour]), &MapSet.put(&1, neighbour))
        |> Map.update(neighbour, MapSet.new([light]), &MapSet.put(&1, light))
      end)
    end)
  end
end
