defmodule Advent.Year2023.Day14 do
  alias AocKit.Parse

  @doc """
  Load on the north support beam after tilting the platform north.
  """
  def part1(input) do
    input
    |> parse_input()
    |> tilt(:north)
    |> load()
  end

  @doc """
  Load after a billion spin cycles, found by detecting the repeating states.
  """
  def part2(input) do
    grid = parse_input(input)
    {start, period} = repeat(grid)

    cycles =
      if 1_000_000_000 <= start,
        do: 1_000_000_000,
        else: start + rem(1_000_000_000 - start, period)

    1..cycles//1
    |> Enum.reduce(grid, fn _, grid -> spin_cycle(grid) end)
    |> load()
  end

  # Where the states start repeating, and how long the loop is.
  defp repeat(grid), do: repeat(grid, %{}, 0)

  defp repeat(grid, seen, cycle) do
    case Map.fetch(seen, grid) do
      {:ok, first} -> {first, cycle - first}
      :error -> repeat(spin_cycle(grid), Map.put(seen, grid, cycle), cycle + 1)
    end
  end

  @doc false
  def load(grid) do
    height = length(grid)

    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} -> for {"O", _x} <- Enum.with_index(row), do: height - y end)
    |> Enum.sum()
  end

  defp spin_cycle(grid), do: Enum.reduce([:north, :west, :south, :east], grid, &tilt(&2, &1))

  defp tilt(grid, :north), do: grid |> transpose() |> tilt(:west) |> transpose()
  defp tilt(grid, :south), do: grid |> Enum.reverse() |> tilt(:north) |> Enum.reverse()
  defp tilt(grid, :west), do: Enum.map(grid, &push_left/1)

  defp tilt(grid, :east),
    do: grid |> Enum.map(&Enum.reverse/1) |> tilt(:west) |> Enum.map(&Enum.reverse/1)

  # Rocks roll as far left as the line allows.
  defp push_left(line) do
    line
    |> Enum.chunk_by(&(&1 == "#"))
    |> Enum.flat_map(fn
      ["#" | _] = segment -> segment
      segment -> Enum.sort(segment, :desc)
    end)
  end

  defp transpose(grid) do
    grid |> Enum.zip() |> Enum.map(&Tuple.to_list/1)
  end

  @doc false
  def parse_input(input) do
    input |> Parse.lines() |> Enum.map(&String.codepoints/1)
  end
end
