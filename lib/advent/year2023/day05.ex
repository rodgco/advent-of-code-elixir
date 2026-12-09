defmodule Advent.Year2023.Day05 do
  @doc """
  Lowest location for the individual seeds.
  """
  def part1(input) do
    {seeds, blocks} = parse_input(input)

    seeds
    |> Enum.map(fn seed -> {seed, seed + 1} end)
    |> lowest_location(blocks)
  end

  @doc """
  Lowest location when the seeds are given as start and length ranges.
  """
  def part2(input) do
    {seeds, blocks} = parse_input(input)

    seeds
    |> Enum.chunk_every(2)
    |> Enum.map(fn [start, length] -> {start, start + length} end)
    |> lowest_location(blocks)
  end

  defp lowest_location(ranges, blocks) do
    blocks
    |> Enum.reduce(ranges, fn changes, ranges ->
      Enum.flat_map(ranges, &map_range(&1, changes))
    end)
    |> Enum.map(&elem(&1, 0))
    |> Enum.min()
  end

  # A range that overlaps a change is split into the shifted overlap and the
  # parts that stay where they are.
  defp map_range({start, stop} = range, changes) do
    case Enum.find(changes, fn {change_start, change_stop, _delta} ->
           overlaps?(range, {change_start, change_stop})
         end) do
      nil ->
        [range]

      {change_start, change_stop, delta} ->
        overlap = {max(start, change_start), min(stop, change_stop)}

        [
          {elem(overlap, 0) + delta, elem(overlap, 1) + delta},
          {start, min(stop, change_start)},
          {max(start, change_stop), stop}
        ]
        |> Enum.filter(fn {from, to} -> from < to end)
    end
  end

  defp overlaps?({start, stop}, {change_start, change_stop}) do
    min(stop, change_stop) > max(start, change_start)
  end

  @doc false
  def parse_input(input) do
    [seed_line | block_lines] = String.split(input, "\n\n", trim: true)

    seeds =
      seed_line
      |> String.replace("seeds: ", "")
      |> String.split(" ", trim: true)
      |> Enum.map(&String.to_integer/1)

    blocks =
      Enum.map(block_lines, fn block ->
        block
        |> String.split("\n", trim: true)
        |> tl()
        |> Enum.map(fn line ->
          [destination, source, size] =
            line |> String.split(" ", trim: true) |> Enum.map(&String.to_integer/1)

          {source, source + size, destination - source}
        end)
      end)

    {seeds, blocks}
  end
end
