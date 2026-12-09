defmodule Advent.Year2023.Day12 do
  @doc """
  Number of arrangements of working and broken springs that fit the groups.
  """
  def part1(input) do
    :ets.new(:springs, [:named_table, :public, :set])

    input
    |> parse_input()
    |> Enum.map(fn {springs, groups} -> arrangements(springs, groups, 0) end)
    |> Enum.sum()
    |> tap(fn _ -> :ets.delete(:springs) end)
  end

  @doc """
  Same, with every row unfolded five times.
  """
  def part2(input) do
    :ets.new(:springs, [:named_table, :public, :set])

    input
    |> parse_input()
    |> Enum.map(fn {springs, groups} ->
      unfolded = springs |> List.duplicate(5) |> Enum.join("?")
      arrangements(unfolded, List.duplicate(groups, 5) |> List.flatten(), 0)
    end)
    |> Enum.sum()
    |> tap(fn _ -> :ets.delete(:springs) end)
  end

  # Walks the springs keeping the length of the current run of `#`.
  defp arrangements("", groups, run) do
    if run > 0 do
      if groups == [run], do: 1, else: 0
    else
      if groups == [], do: 1, else: 0
    end
  end

  defp arrangements(springs, groups, run) do
    key = {springs, groups, run}

    case :ets.lookup(:springs, key) do
      [{_key, total}] ->
        total

      [] ->
        total = sum(springs, groups, run)
        :ets.insert(:springs, {key, total})
        total
    end
  end

  defp sum(springs, groups, run) do
    case String.next_grapheme(springs) do
      {".", rest} ->
        case {run, groups} do
          {0, _} -> arrangements(rest, groups, 0)
          {length, [length | remaining]} -> arrangements(rest, remaining, 0)
          _ -> 0
        end

      {"#", rest} ->
        arrangements(rest, groups, run + 1)

      {"?", rest} ->
        through_dot =
          case {run, groups} do
            {0, _} -> arrangements(rest, groups, 0)
            {length, [length | remaining]} -> arrangements(rest, remaining, 0)
            _ -> 0
          end

        through_dot + arrangements(rest, groups, run + 1)
    end
  end

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [springs, groups] = String.split(line, " ")

      {springs, groups |> String.split(",", trim: true) |> Enum.map(&String.to_integer/1)}
    end)
  end
end
