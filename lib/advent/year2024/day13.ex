defmodule Advent.Year2024.Day13 do
  @doc """
  Fewest tokens needed to win every winnable prize.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn %{a: a, b: b} -> 3 * a + b end)
    |> Enum.sum()
  end

  @doc """
  Same, with every prize 10000000000000 further away on both axes.
  """
  def part2(input) do
    input
    |> parse_input(10_000_000_000_000)
    |> Enum.map(fn %{a: a, b: b} -> 3 * a + b end)
    |> Enum.sum()
  end

  @doc false
  # Solves the two equations exactly: A button presses cost 3 tokens, B costs 1.
  def parse_input(input, offset \\ 0) do
    input
    |> String.split("\n", trim: true)
    |> Enum.chunk_every(3)
    |> Enum.flat_map(fn [button_a, button_b, prize] ->
      [ax, ay] = numbers(button_a)
      [bx, by] = numbers(button_b)
      [px, py] = numbers(prize) |> Enum.map(&(&1 + offset))

      case presses(ax, ay, bx, by, px, py) do
        {a, b} -> [%{a: a, b: b}]
        nil -> []
      end
    end)
  end

  defp presses(ax, ay, bx, by, px, py) do
    determinant = ax * by - ay * bx

    if determinant == 0 do
      nil
    else
      a = px * by - py * bx
      b = ax * py - ay * px

      if rem(a, determinant) == 0 and rem(b, determinant) == 0 do
        a = div(a, determinant)
        b = div(b, determinant)

        if a >= 0 and b >= 0, do: {a, b}, else: nil
      end
    end
  end

  defp numbers(line),
    do: Regex.scan(~r/\d+/, line) |> Enum.map(fn [n] -> String.to_integer(n) end)
end
