defmodule Advent.Year2026.Day12 do
  alias AocKit.Grid
  alias AocKit.Parse
  alias AocKit.Search

  # Ports of a room, clockwise from the top.
  @ports [:top, :bottom, :left, :right]

  # One recursive deployment of room T, then eight more recursive expansions,
  # then every room deployed in mundane mode: nine nested levels in all.
  @levels 9

  @infinity 1_000_000_000_000_000_000

  @doc """
  Returns the fewest steps from the left column to the right column.

  The workshop is far too large to build, so each block is reduced to a
  four-port gadget: the shortest distance between the openings at the middle of
  its four sides. Every other opening on a block's boundary is a dead end, so
  those four ports describe the whole block. A mundane room is the base gadget,
  and expanding a block one more time means solving a small grid of the gadgets
  from the level below.
  """
  def part1(input) do
    {size, rooms} = parse(input)

    matrix =
      Enum.reduce(1..@levels, base_matrices(size, rooms), fn _, matrices ->
        expand_matrices(size, rooms, matrices)
      end)
      |> Map.fetch!("T")

    Map.fetch!(matrix, {:left, :right})
  end

  @doc """
  Returns the answer to the final delivery.

  Part two is not another search: it is the "Deliver The Supplies" step at the
  end of the event, whose only answer is zero.
  """
  def part2(_input), do: 0

  # Parsing

  # Every room is a header, its recursive grid, then its mundane grid, and the
  # three pieces are separated by blank lines.
  defp parse(input) do
    rooms =
      input
      |> Parse.blocks()
      |> Enum.chunk_every(3)
      |> Map.new(fn [header, recursive, mundane] ->
        [_, name] = Regex.run(~r/Room "(.)":/, header)

        {name,
         %{
           recursive: Parse.lines(recursive),
           mundane: Parse.lines(mundane)
         }}
      end)

    {rooms |> Map.values() |> hd() |> Map.fetch!(:mundane) |> length(), rooms}
  end

  # Doorways

  defp door_positions(size) do
    middle = div(size, 2)

    [
      top: {middle, 0},
      bottom: {middle, size - 1},
      left: {0, middle},
      right: {size - 1, middle}
    ]
  end

  defp base_matrices(size, rooms) do
    doors = door_positions(size)

    Map.new(rooms, fn {name, room} ->
      grid = Grid.parse(Enum.join(room.mundane, "\n"))

      distances =
        Map.new(doors, fn {from_name, from} ->
          {from_name,
           Search.distances(from, fn position ->
             position
             |> Grid.cardinal()
             |> Enum.filter(&(Grid.at(grid, &1) not in [nil, "#"]))
           end)}
        end)

      matrix =
        for {from_name, distance} <- distances,
            {to_name, to} <- doors,
            into: %{},
            do: {{from_name, to_name}, Map.get(distance, to, @infinity)}

      {name, matrix}
    end)
  end

  # Recursive expansion

  defp expand_matrices(size, rooms, matrices) do
    Map.new(rooms, fn {name, room} ->
      {name, expand_block(size, room.recursive, matrices)}
    end)
  end

  # Solves the grid of sub-blocks as a weighted graph over `{row, column, port}`
  # states. Only the opening in the middle of each side of the block matters,
  # which is the matching port of the sub-block in the middle of that side.
  defp expand_block(size, recursive, matrices) do
    grid =
      recursive
      |> Enum.map(fn line -> line |> String.graphemes() |> List.to_tuple() end)
      |> List.to_tuple()

    middle = div(size, 2)

    doors = [
      top: {0, middle, :top},
      bottom: {size - 1, middle, :bottom},
      left: {middle, 0, :left},
      right: {middle, size - 1, :right}
    ]

    distances =
      Map.new(doors, fn {name, start} ->
        {name, Search.dijkstra(start, expander(size, grid, matrices))}
      end)

    for {from, _} <- doors, {to, target} <- doors, into: %{} do
      {{from, to}, Map.get(distances[from], target, @infinity)}
    end
  end

  defp expander(size, grid, matrices) do
    fn {row, column, port} ->
      room = grid |> elem(row) |> elem(column)
      matrix = Map.fetch!(matrices, room)

      inside =
        for next <- @ports,
            next != port,
            cost = Map.get(matrix, {port, next}, @infinity),
            cost < @infinity,
            do: {{row, column, next}, cost}

      outside =
        case port do
          :top when row > 0 -> [{{row - 1, column, :bottom}, 1}]
          :bottom when row + 1 < size -> [{{row + 1, column, :top}, 1}]
          :left when column > 0 -> [{{row, column - 1, :right}, 1}]
          :right when column + 1 < size -> [{{row, column + 1, :left}, 1}]
          _ -> []
        end

      inside ++ outside
    end
  end
end
