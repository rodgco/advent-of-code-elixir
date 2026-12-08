defmodule Advent.Year2024.Day11 do
  @doc """
  Counts the stones after 25 blinks.
  """
  def part1(input) do
    blink_times(input, 25)
  end

  @doc """
  Counts the stones after 75 blinks.
  """
  def part2(input) do
    blink_times(input, 75)
  end

  @doc false
  def blink_times(input, times) do
    input
    |> parse_input()
    |> blink(times)
    |> total()
  end

  defp parse_input(input) do
    input
    |> String.split()
    |> Enum.map(&String.to_integer/1)
    |> Enum.frequencies()
  end

  # Stones with the same number always behave the same, so the stones are kept
  # as a count per engraved number instead of a list.
  defp blink(stones, 0), do: stones

  defp blink(stones, times) do
    stones
    |> Enum.reduce(%{}, fn {stone, count}, acc -> step(stone, count, acc) end)
    |> blink(times - 1)
  end

  defp step(0, count, stones), do: add(stones, 1, count)

  defp step(stone, count, stones) do
    digits = Integer.to_string(stone)

    if rem(byte_size(digits), 2) == 0 do
      half = div(byte_size(digits), 2)
      <<left::binary-size(half), right::binary>> = digits

      stones
      |> add(String.to_integer(left), count)
      |> add(String.to_integer(right), count)
    else
      add(stones, stone * 2024, count)
    end
  end

  defp add(stones, stone, count), do: Map.update(stones, stone, count, &(&1 + count))

  defp total(stones), do: stones |> Map.values() |> Enum.sum()
end
