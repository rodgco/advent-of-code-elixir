defmodule Mix.Tasks.Y2023.D14.P1 do
  use Mix.Task

  import Advent.Year2023.Day14

  @shortdoc "Day 14 Part 1"
  def run(args) do
    input = Advent.Input.get!(14, 2023)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_1: fn -> input |> part1() end}),
      else:
        input
        |> part1()
        |> IO.inspect(label: "Part 1 Results")
  end
end
