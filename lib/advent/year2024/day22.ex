defmodule Advent.Year2024.Day22 do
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

  def part2(input) do
    input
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
    input |> String.split("\n", trim: true) |> Enum.map(&String.to_integer/1)
  end
end
