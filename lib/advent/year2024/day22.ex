defmodule Advent.Year2024.Day22 do
  alias AocKit.Parse

  @modulus 16_777_216

  @doc """
  Sum of the 2000th secret number of every buyer.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn secret -> nth(secret, 2000) end)
    |> Enum.sum()
  end

  @doc """
  Most bananas buyable with a single sequence of four price changes.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.reduce(%{}, fn secret, totals ->
      secret
      |> price_windows()
      |> Enum.reduce(totals, fn {key, price}, totals ->
        Map.update(totals, key, price, &(&1 + price))
      end)
    end)
    |> Map.values()
    |> Enum.max()
  end

  # Each sequence of four changes, mapped to the price the first time it shows
  # up for this buyer.
  defp price_windows(secret) do
    prices =
      0..2000
      |> Enum.map_reduce(secret, fn _, secret ->
        {Integer.mod(secret, 10), next_secret(secret)}
      end)
      |> elem(0)

    prices
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [first, second] -> {second - first, second} end)
    |> Enum.chunk_every(4, 1, :discard)
    |> Enum.map(fn changes ->
      key = Enum.reduce(changes, 0, fn {change, _price}, key -> key * 19 + change + 9 end)
      {key, changes |> List.last() |> elem(1)}
    end)
    |> Enum.uniq_by(&elem(&1, 0))
  end

  @doc false
  def next_secret(secret) do
    secret
    |> Bitwise.bxor(secret * 64)
    |> Integer.mod(@modulus)
    |> then(&Bitwise.bxor(&1, div(&1, 32)))
    |> Integer.mod(@modulus)
    |> then(&Bitwise.bxor(&1, &1 * 2048))
    |> Integer.mod(@modulus)
  end

  defp nth(secret, 0), do: secret
  defp nth(secret, times), do: nth(next_secret(secret), times - 1)

  @doc false
  def parse_input(input) do
    input |> Parse.lines() |> Enum.map(&String.to_integer/1)
  end
end
