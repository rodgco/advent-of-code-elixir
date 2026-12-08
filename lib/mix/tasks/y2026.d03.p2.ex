defmodule Mix.Tasks.Y2026.D03.P2 do
  use Mix.Task

  import Advent.Year2026.Day03

  @shortdoc "Day 03 Part 2"
  def run(args) do
    input = Advent.Input.get!(3, 2026)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_2: fn -> input |> part2() end}),
      else:
        input
        |> part2()
        |> IO.inspect(label: "Part 2 Results")
  end
end
