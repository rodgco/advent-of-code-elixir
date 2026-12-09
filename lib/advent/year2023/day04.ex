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

  @doc """
  Total number of scratchcards once copies are counted.
  """
  def part2(input) do
    cards = parse_input(input)
    total = length(cards)
    counts = Map.new(1..total//1, fn id -> {id, 1} end)

    cards
    |> Enum.reduce(counts, fn {id, winning, mine}, counts ->
      copies = Map.fetch!(counts, id)

      case matches(winning, mine) do
        0 ->
          counts

        matched ->
          Enum.reduce((id + 1)..(id + matched)//1, counts, fn other, counts ->
            Map.update(counts, other, copies, &(&1 + copies))
          end)
      end
    end)
    |> Map.values()
    |> Enum.sum()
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
