defmodule Elixir.Mix.Tasks.Y2023.D03.P1 do
  use Mix.Task

  import Elixir.Advent.Year2023.Day03

  @shortdoc "Day 03 Part 1"
  def run(args) do
    input = Advent.Input.get!(3, 2023)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_1: fn -> input |> part1() end}),
      else:
        input
        |> part1()
        |> IO.inspect(label: "Part 1 Results")
  end
end
