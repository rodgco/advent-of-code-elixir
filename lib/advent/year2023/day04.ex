defmodule Advent.Year2023.Day04 do
  @doc """
  Points of every scratchcard: one point for the first match, doubled after.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn {_id, winning, mine} -> matches(winning, mine) end)
    |> Enum.sum_by(fn
      0 -> 0
      matches -> Integer.pow(2, matches - 1)
    end)
  end

  def part2(input) do
    input
  end

  defp matches(winning, mine) do
    mine |> MapSet.new() |> MapSet.intersection(MapSet.new(winning)) |> MapSet.size()
  end

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [card, numbers] = String.split(line, ": ")
      id = card |> String.replace("Card ", "") |> String.trim() |> String.to_integer()
      [winning, mine] = String.split(numbers, " | ")

      {id, split_numbers(winning), split_numbers(mine)}
    end)
  end

  defp split_numbers(text) do
    text |> String.split(" ", trim: true) |> Enum.map(&String.to_integer/1)
  end
end
