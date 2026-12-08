defmodule Advent.Year2026.Day02Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day02
  @moduletag :"y2026.d02"
  @moduletag :y2026

  @tag :"y2026.d02.p1"
  test "part1" do
    input = "obbvb"

    result = part1(input)

    assert 16 === result
  end

  @tag :"y2026.d02.p2"
  test "part2" do
    input = "rybryb"

    result = part2(input)

    assert 32 === result
  end
end
