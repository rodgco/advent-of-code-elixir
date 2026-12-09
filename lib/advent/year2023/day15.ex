defmodule Advent.Year2023.Day15 do
  @doc """
  Sum of the hashes of every step.
  """
  def part1(input) do
    input
    |> steps()
    |> Enum.map(&hash/1)
    |> Enum.sum()
  end

  defp hash(text) do
    text
    |> String.to_charlist()
    |> Enum.reduce(0, fn char, value -> rem((value + char) * 17, 256) end)
  end

  defp steps(input), do: input |> String.trim() |> String.split(",", trim: true)

  def part2(input) do
    input
  end
end
