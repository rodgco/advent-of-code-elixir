defmodule Elixir.Mix.Tasks.Y2024.D22.P1 do
  use Mix.Task

  import Elixir.Advent.Year2024.Day22

  @shortdoc "Day 22 Part 1"
  def run(args) do
    input = Advent.Input.get!(22, 2024)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_1: fn -> input |> part1() end}),
      else:
        input
        |> part1()
        |> IO.inspect(label: "Part 1 Results")
  end
end
