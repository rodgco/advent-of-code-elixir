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

  def part2(input) do
    input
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
