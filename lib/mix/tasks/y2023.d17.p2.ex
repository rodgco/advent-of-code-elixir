defmodule Elixir.Mix.Tasks.Y2023.D17.P2 do
  use Mix.Task

  import Elixir.Advent.Year2023.Day17

  @shortdoc "Day 17 Part 2"
  def run(args) do
    input = Advent.Input.get!(17, 2023)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_2: fn -> input |> part2() end}),
      else:
        input
        |> part2()
        |> IO.inspect(label: "Part 2 Results")
  end
end
