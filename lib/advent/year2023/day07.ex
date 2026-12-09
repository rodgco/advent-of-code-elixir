defmodule Advent.Year2023.Day07 do
  alias AocKit.Parse

  @cards "23456789TJQKA"

  @doc """
  Total winnings with the plain card order.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn {hand, bid} -> {strength(hand, @cards), String.graphemes(hand), bid} end)
    |> winnings()
  end

  @doc """
  Total winnings when `J` is a joker: the weakest card, and wild.
  """
  def part2(input) do
    order = "J23456789TQKA"

    input
    |> parse_input()
    |> Enum.map(fn {hand, bid} -> {strength(hand, order, true), String.graphemes(hand), bid} end)
    |> winnings()
  end

  defp winnings(hands) do
    hands
    |> Enum.sort()
    |> Enum.with_index(1)
    |> Enum.map(fn {{_type, _cards, bid}, rank} -> bid * rank end)
    |> Enum.sum()
  end

  # Each hand is worth its type, then its cards from left to right.
  defp strength(hand, order, jokers? \\ false) do
    cards = String.graphemes(hand)
    {type(cards, jokers?), Enum.map(cards, &card_value(&1, order))}
  end

  defp card_value(card, order), do: order |> String.graphemes() |> Enum.find_index(&(&1 == card))

  defp type(cards, false) do
    cards
    |> Enum.frequencies()
    |> Map.values()
    |> Enum.sort(:desc)
    |> kind()
  end

  # A joker makes the biggest group bigger, so it always pays to add them all
  # to the most common card.
  defp type(cards, true) do
    jokers = Enum.count(cards, &(&1 == "J"))
    counts = cards |> Enum.reject(&(&1 == "J")) |> Enum.frequencies() |> Map.values()

    case Enum.sort(counts, :desc) do
      [] -> 6
      [most | rest] -> kind([most + jokers | rest])
    end
  end

  defp kind([5]), do: 6
  defp kind([4, 1]), do: 5
  defp kind([3, 2]), do: 4
  defp kind([3, 1, 1]), do: 3
  defp kind([2, 2, 1]), do: 2
  defp kind([2, 1, 1, 1]), do: 1
  defp kind([1, 1, 1, 1, 1]), do: 0

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line ->
      [hand, bid] = String.split(line, " ")
      {hand, String.to_integer(bid)}
    end)
  end
end
