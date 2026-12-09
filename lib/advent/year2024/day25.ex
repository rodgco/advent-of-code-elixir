defmodule Advent.Year2024.Day25 do
  @doc """
  Number of key and lock pairs that fit together.
  """
  def part1(input) do
    {locks, keys} = parse_input(input)

    pairs = for lock <- locks, key <- keys, fits?(lock, key), do: {lock, key}

    length(pairs)
  end

  def part2(_input), do: "all stars"

  defp fits?(lock, key) do
    lock
    |> Enum.zip(key)
    |> Enum.all?(fn {lock_height, key_height} -> lock_height + key_height <= 5 end)
  end

  @doc false
  def parse_input(input) do
    schematics =
      input
      |> String.split("\n\n", trim: true)
      |> Enum.map(fn schematic ->
        schematic |> String.split("\n", trim: true) |> Enum.map(&String.codepoints/1)
      end)

    locks = for rows <- schematics, hd(hd(rows)) == "#", do: heights(rows)
    keys = for rows <- schematics, hd(hd(rows)) == ".", do: heights(rows)

    {locks, keys}
  end

  defp heights(rows) do
    rows
    |> Enum.map(&Enum.with_index/1)
    |> Enum.reduce(%{}, fn row, columns ->
      Enum.reduce(row, columns, fn {cell, x}, columns ->
        if cell == "#", do: Map.update(columns, x, 1, &(&1 + 1)), else: columns
      end)
    end)
    |> then(fn columns -> Enum.map(0..4, fn x -> Map.fetch!(columns, x) - 1 end) end)
  end
end
