defmodule Advent.Year2026.Day06 do
  alias AocKit.Parse

  # Lights 1, 2 and 3 and the coordinates they must end up at.
  @anchors [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}]

  # Flips and rotations of the grid: the eight ways to map `{x, y}` onto axes.
  @symmetries [
    {1, 0, 0, 1},
    {1, 0, 0, -1},
    {-1, 0, 0, 1},
    {-1, 0, 0, -1},
    {0, 1, 1, 0},
    {0, 1, -1, 0},
    {0, -1, 1, 0},
    {0, -1, -1, 0}
  ]

  @doc """
  Returns the ID of the light in the middle of the grid.
  """
  def part1(input) do
    coordinates = input |> parse_input() |> light_coordinates()
    middle = div(size(coordinates) - 1, 2)

    Enum.find_value(coordinates, fn {light, position} ->
      if position == {middle, middle}, do: light
    end)
  end

  @doc """
  Returns the coordinates of the light with ID 2026 once the grid is flipped
  and rotated to line up the lights 1, 2 and 3, as a `"x,y"` string.
  """
  def part2(input) do
    {x, y} = place(input, @anchors, 2026)

    "#{x},#{y}"
  end

  @doc false
  # Coordinates of `light` after flipping and rotating the grid so that each
  # anchor lands on its wanted coordinates.
  def place(input, anchors, light) do
    coordinates = input |> parse_input() |> light_coordinates()

    coordinates
    |> orientation(anchors)
    |> then(& &1.(Map.fetch!(coordinates, light)))
  end

  # The lights form a square grid graph. Two corners are enough to place every
  # light: their distances give the coordinates, since a corner is at distance
  # `x + y` and a neighbouring corner at distance `(size - 1 - x) + y`.
  defp light_coordinates(adjacency) do
    size = size(adjacency)
    corner = corner(adjacency)
    from_corner = distances(adjacency, corner)

    neighbouring_corner =
      from_corner
      |> Enum.filter(fn {light, distance} ->
        distance == size - 1 and degree(adjacency, light) == 2
      end)
      |> Enum.map(fn {light, _distance} -> light end)
      |> hd()

    from_neighbour = distances(adjacency, neighbouring_corner)

    Map.new(adjacency, fn {light, _neighbours} ->
      first = from_corner[light]
      second = from_neighbour[light]

      {light, {div(first - second + size - 1, 2), div(first + second - (size - 1), 2)}}
    end)
  end

  defp orientation(coordinates, [{first, {first_x, first_y}} | rest]) do
    {from_x, from_y} = Map.fetch!(coordinates, first)

    Enum.find_value(@symmetries, fn flip ->
      {moved_x, moved_y} = symmetry(flip, {from_x, from_y})
      offset = {first_x - moved_x, first_y - moved_y}

      if Enum.all?(rest, &matches?(&1, coordinates, flip, offset)) do
        fn {x, y} ->
          {moved_x, moved_y} = symmetry(flip, {x, y})
          {moved_x + elem(offset, 0), moved_y + elem(offset, 1)}
        end
      end
    end)
  end

  defp matches?({light, {expected_x, expected_y}}, coordinates, flip, {offset_x, offset_y}) do
    {from_x, from_y} = Map.fetch!(coordinates, light)
    {moved_x, moved_y} = symmetry(flip, {from_x, from_y})

    moved_x + offset_x == expected_x and moved_y + offset_y == expected_y
  end

  defp symmetry({a, b, c, d}, {x, y}), do: {a * x + b * y, c * x + d * y}

  defp size(adjacency), do: adjacency |> map_size() |> :math.sqrt() |> round()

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
    |> Parse.lines()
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
