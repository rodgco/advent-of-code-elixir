defmodule Advent.Year2024.Day08 do
  alias AocKit.Parse

  @doc """
  Counts the antinodes created by pairs of same-frequency antennas.
  """
  def part1(input) do
    {width, height, antennas} = parse_input(input)

    antinodes =
      for {_frequency, positions} <- antennas,
          [first, second] <- pairs(positions),
          antinode <- [antinode(first, second), antinode(second, first)],
          inside?({width, height}, antinode),
          into: MapSet.new(),
          do: antinode

    MapSet.size(antinodes)
  end

  @doc """
  Counts every in-bounds position in line with at least two antennas of the
  same frequency, at any distance.
  """
  def part2(input) do
    {width, height, antennas} = parse_input(input)

    antinodes =
      for {_frequency, positions} <- antennas,
          [first, second] <- pairs(positions),
          antinode <- line(first, second, {width, height}),
          into: MapSet.new(),
          do: antinode

    MapSet.size(antinodes)
  end

  # Every position along the line through both antennas, in both directions.
  defp line({x1, y1} = first, {x2, y2} = second, bounds) do
    {dx, dy} = {x2 - x1, y2 - y1}

    ahead =
      Stream.iterate(second, fn {x, y} -> {x + dx, y + dy} end)
      |> Stream.take_while(&inside?(bounds, &1))
      |> Enum.to_list()

    behind =
      Stream.iterate(first, fn {x, y} -> {x - dx, y - dy} end)
      |> Stream.take_while(&inside?(bounds, &1))
      |> Enum.to_list()

    ahead ++ behind
  end

  # One antinode sits twice as far from `first` as `second` does.
  defp antinode({x1, y1}, {x2, y2}), do: {2 * x1 - x2, 2 * y1 - y2}

  defp pairs([]), do: []
  defp pairs([first | rest]), do: Enum.map(rest, &[first, &1]) ++ pairs(rest)

  defp inside?({width, height}, {x, y}), do: x in 0..(width - 1)//1 and y in 0..(height - 1)//1

  defp parse_input(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.codepoints/1)

    antennas =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          cell != ".",
          reduce: %{} do
        antennas -> Map.update(antennas, cell, [{x, y}], &[{x, y} | &1])
      end

    {rows |> hd() |> length(), length(rows), antennas}
  end
end
