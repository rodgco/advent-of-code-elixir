defmodule Advent.Year2026.Day01 do
  @doc """
  Multiplies the three IDs that appear most often in the list.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end, :desc)
    |> Enum.take(3)
    |> Enum.map(fn {id, _count} -> id end)
    |> Enum.product()
  end

  @doc """
  Multiplies the three IDs that appear least often in the list.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end)
    |> Enum.take(3)
    |> Enum.map(fn {id, _count} -> id end)
    |> Enum.product()
  end

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
  end
end
