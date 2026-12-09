defmodule Advent.Year2023.Day12 do
  alias AocKit.{Memo, Parse}

  @doc """
  Number of arrangements of working and broken springs that fit the groups.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn {springs, groups} -> arrangements(springs, groups) end)
    |> Enum.sum()
  end

  @doc """
  Same, with every row unfolded five times.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(fn {springs, groups} ->
      unfolded = springs |> List.duplicate(5) |> Enum.join("?")
      arrangements(unfolded, List.duplicate(groups, 5) |> List.flatten())
    end)
    |> Enum.sum()
  end

  # Walks the springs keeping the length of the current run of `#`, memoising
  # on (springs, groups, run).
  defp arrangements(springs, groups) do
    count =
      Memo.memo(fn
        _recur, {"", groups, run} ->
          cond do
            run > 0 -> if groups == [run], do: 1, else: 0
            true -> if groups == [], do: 1, else: 0
          end

        recur, {springs, groups, run} ->
          walk(springs, groups, run, recur)
      end)

    count.({springs, groups, 0})
  end

  defp walk(springs, groups, run, recur) do
    case String.next_grapheme(springs) do
      {".", rest} -> close_group(rest, groups, run, recur)
      {"#", rest} -> recur.({rest, groups, run + 1})
      {"?", rest} -> close_group(rest, groups, run, recur) + recur.({rest, groups, run + 1})
    end
  end

  defp close_group(rest, groups, run, recur) do
    case {run, groups} do
      {0, _} -> recur.({rest, groups, 0})
      {length, [length | remaining]} -> recur.({rest, remaining, 0})
      _ -> 0
    end
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line ->
      [springs, groups] = String.split(line, " ")

      {springs, groups |> String.split(",", trim: true) |> Enum.map(&String.to_integer/1)}
    end)
  end
end
