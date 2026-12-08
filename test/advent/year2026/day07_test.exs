defmodule Advent.Year2026.Day07Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day07
  @moduletag :"y2026.d07"
  @moduletag :y2026

  @example """
  A is at 10606,13707
  B is +17,-161 from A
  C is -91,+60 from D
  E is at 10379,13888
  G is +0,-0 from H
  SHOVEL is between F and C
  F is at 9960,13817
  D is between E and B
  """

  @tag :"y2026.d07.p1"
  test "part1" do
    result = part1(@example)

    assert "10185,13797" === result
  end

  @tag :"y2026.d07.p2"
  test "part2 solves loops of instructions that propagation cannot" do
    rules = [
      {:at, "A", {0, 0}},
      {:at, "D", {10, 0}},
      {:between, "B", "A", "C"},
      {:between, "C", "B", "D"}
    ]

    xs = solve(rules, :x)

    assert 10 / 3 === xs["B"]
    assert 20 / 3 === xs["C"]
  end

  @tag :"y2026.d07.p2"
  test "part2 agrees with part1 on the example" do
    xs = @example |> parse_input() |> solve(:x)

    assert 10185.0 === xs["SHOVEL"]
  end
end
