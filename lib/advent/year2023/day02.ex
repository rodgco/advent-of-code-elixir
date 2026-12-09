defmodule Advent.Year2023.Day02 do
  alias AocKit.Parse

  @maximum %{"red" => 12, "green" => 13, "blue" => 14}

  @doc """
  Sum of the ids of the games that are possible with the given cube counts.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.filter(fn {_id, rounds} -> possible?(rounds) end)
    |> Enum.map(&elem(&1, 0))
    |> Enum.sum()
  end

  defp possible?(rounds) do
    Enum.all?(rounds, fn round ->
      Enum.all?(round, fn {color, count} -> count <= Map.fetch!(@maximum, color) end)
    end)
  end

  @doc """
  Sum of the power of the smallest possible set of cubes for every game.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(fn {_id, rounds} -> power(rounds) end)
    |> Enum.sum()
  end

  defp power(rounds) do
    rounds
    |> Enum.flat_map(&Map.to_list/1)
    |> Enum.reduce(%{}, fn {color, count}, fewest ->
      Map.update(fewest, color, count, &max(&1, count))
    end)
    |> Map.values()
    |> Enum.product()
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line ->
      [game, rounds] = String.split(line, ": ")
      id = game |> String.replace("Game ", "") |> String.to_integer()

      cubes =
        rounds
        |> String.split("; ")
        |> Enum.map(fn round ->
          round
          |> String.split(", ")
          |> Map.new(fn cube ->
            [count, color] = String.split(cube, " ")
            {color, String.to_integer(count)}
          end)
        end)

      {id, cubes}
    end)
  end
end
