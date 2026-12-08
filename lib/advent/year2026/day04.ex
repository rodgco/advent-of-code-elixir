defmodule Advent.Year2026.Day04 do
  @doc """
  Sums the fewest printer instructions needed to reprint every barcode.
  """
  def part1(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&min_instructions/1)
    |> Enum.sum()
  end

  @doc """
  Treats the whole document as a single barcode and returns its fewest
  printer instructions.
  """
  def part2(input) do
    barcode =
      input
      |> String.split("\n", trim: true)
      |> Enum.join()

    barcode
    |> known_colors()
    |> conflicting_distances()
    |> minimal_period(String.length(barcode))
  end

  # Positions of the readable colors in the barcode.
  defp known_colors(barcode) do
    barcode
    |> String.to_charlist()
    |> Enum.with_index()
    |> Enum.reject(fn {color, _index} -> color == ?? end)
    |> Enum.map(fn {color, index} -> {index, color} end)
  end

  # Distances between two readable colors that differ: no period may be a
  # divisor of any of them, otherwise those two would share an instruction.
  defp conflicting_distances(colors) do
    for {first, first_color} <- colors,
        {second, second_color} <- colors,
        first < second,
        first_color != second_color,
        into: MapSet.new() do
      second - first
    end
  end

  # A period is impossible exactly when it divides one of those distances, so
  # the answer is the smallest period left over.
  defp minimal_period(distances, length) do
    impossible =
      for distance <- distances, divisor <- divisors(distance), into: MapSet.new() do
        divisor
      end

    Enum.find(1..length, fn period -> not MapSet.member?(impossible, period) end)
  end

  defp divisors(number) do
    1..(number |> :math.sqrt() |> trunc())
    |> Enum.flat_map(fn candidate ->
      cond do
        rem(number, candidate) != 0 -> []
        candidate == div(number, candidate) -> [candidate]
        true -> [candidate, div(number, candidate)]
      end
    end)
  end

  defp min_instructions(barcode) do
    barcode
    |> String.length()
    |> then(&Enum.find(1..&1, fn period -> valid_period?(barcode, period) end))
  end

  # Instructions of the given length repeat, so the color at each position has
  # to match the instruction at that position modulo the period. Since `?` can
  # be any color, only two different known colors may never share a position.
  defp valid_period?(barcode, period) do
    result =
      barcode
      |> String.to_charlist()
      |> Enum.with_index()
      |> Enum.reduce_while(%{}, fn
        {??, _index}, instructions ->
          {:cont, instructions}

        {color, index}, instructions ->
          case Map.get(instructions, rem(index, period)) do
            nil -> {:cont, Map.put(instructions, rem(index, period), color)}
            ^color -> {:cont, instructions}
            _other -> {:halt, :conflict}
          end
      end)

    result != :conflict
  end
end
