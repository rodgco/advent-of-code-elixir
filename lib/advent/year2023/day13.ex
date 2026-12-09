defmodule Advent.Year2023.Day13 do
  @doc """
  Sum of the mirror lines of every pattern.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(&score(&1, 0))
    |> Enum.sum()
  end

  @doc """
  Sum of the mirror lines once each pattern has exactly one smudge.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(&score(&1, 1))
    |> Enum.sum()
  end

  # A horizontal mirror is worth 100 per row above it, a vertical one 1 per
  # column to its left.
  defp score(rows, differences) do
    case find_mirror(rows, differences) do
      nil -> find_mirror(transpose(rows), differences)
      line -> line * 100
    end
  end

  defp find_mirror(rows, differences) do
    height = length(rows)

    Enum.find(1..(height - 1)//1, fn line ->
      offsets = 0..(min(line, height - line) - 1)//1

      Enum.sum_by(offsets, fn offset ->
        cells(Enum.at(rows, line - 1 - offset), Enum.at(rows, line + offset))
      end) == differences
    end)
  end

  defp cells(left, right) do
    left
    |> String.to_charlist()
    |> Enum.zip(String.to_charlist(right))
    |> Enum.count(fn {a, b} -> a != b end)
  end

  defp transpose(rows) do
    rows
    |> Enum.map(&String.codepoints/1)
    |> Enum.zip()
    |> Enum.map(fn column -> column |> Tuple.to_list() |> Enum.join() end)
  end

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n\n", trim: true)
    |> Enum.map(&String.split(&1, "\n", trim: true))
  end
end
