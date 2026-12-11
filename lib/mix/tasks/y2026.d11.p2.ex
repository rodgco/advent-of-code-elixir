defmodule Elixir.Mix.Tasks.Y2026.D11.P2 do
  use Mix.Task

  import Elixir.Advent.Year2026.Day11

  @shortdoc "Day 11 Part 2"
  def run(args) do
    input = Advent.Input.get!(11, 2026)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_2: fn -> input |> part2() end}),
      else:
        input
        |> part2()
        |> IO.inspect(label: "Part 2 Results")
  end
end
