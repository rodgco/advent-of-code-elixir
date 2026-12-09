defmodule Advent.Year2023.Day16 do
  alias AocKit.Parse

  @doc """
  Tiles energised by the beam entering at the top left.
  """
  def part1(input) do
    input
    |> parse_input()
    |> energised({{0, 0}, {1, 0}})
  end

  defp energised(grid, start) do
    grid
    |> trace([start], MapSet.new())
    |> MapSet.new(fn {{x, y}, _direction} -> {x, y} end)
    |> MapSet.size()
  end

  # Beams are {position, direction}; a beam stops when it leaves the grid and a
  # state that repeats does not need to be followed again.
  defp trace(_grid, [], seen), do: seen

  defp trace(grid, [{position, direction} = beam | beams], seen) do
    if MapSet.member?(seen, beam) do
      trace(grid, beams, seen)
    else
      case Map.get(grid, position) do
        nil ->
          trace(grid, beams, seen)

        cell ->
          next = step(cell, position, direction)
          trace(grid, next ++ beams, MapSet.put(seen, beam))
      end
    end
  end

  defp step(cell, {x, y}, {dx, dy}) do
    ahead = fn {ndx, ndy} -> {{x + ndx, y + ndy}, {ndx, ndy}} end
    horizontal? = dy == 0

    case cell do
      "." -> [ahead.({dx, dy})]
      "|" -> if horizontal?, do: [ahead.({0, -1}), ahead.({0, 1})], else: [ahead.({dx, dy})]
      "-" -> if horizontal?, do: [ahead.({dx, dy})], else: [ahead.({-1, 0}), ahead.({1, 0})]
      "/" -> [ahead.({-dy, -dx})]
      "\\" -> [ahead.({dy, dx})]
    end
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

  @doc """
  The most tiles any single beam can energise, from every edge.
  """
  def part2(input) do
    grid = parse_input(input)
    {width, height} = bounds(grid)

    starts =
      Enum.flat_map(0..(width - 1), fn x -> [{{x, 0}, {0, 1}}, {{x, height - 1}, {0, -1}}] end) ++
        Enum.flat_map(0..(height - 1), fn y -> [{{0, y}, {1, 0}}, {{width - 1, y}, {-1, 0}}] end)

    starts
    |> Enum.map(&energised(grid, &1))
    |> Enum.max()
  end

  defp bounds(grid) do
    xs = Enum.map(grid, fn {{x, _y}, _cell} -> x end)
    ys = Enum.map(grid, fn {{_x, y}, _cell} -> y end)
    {Enum.max(xs) + 1, Enum.max(ys) + 1}
  end
end
