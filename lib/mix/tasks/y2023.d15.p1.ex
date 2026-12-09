defmodule Mix.Tasks.Y2023.D15.P1 do
  use Mix.Task

  import Advent.Year2023.Day15

  @shortdoc "Day 15 Part 1"
  def run(args) do
    input = Advent.Input.get!(15, 2023)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_1: fn -> input |> part1() end}),
      else:
        input
        |> part1()
        |> IO.inspect(label: "Part 1 Results")
  end
end
