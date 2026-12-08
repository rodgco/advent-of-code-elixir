defmodule Advent.Year2026.Day07Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day07
  @moduletag :"y2026.d07"
  @moduletag :y2026

  @tag :"y2026.d07.p1"
  test "part1" do
    input = """
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """

    result = part1(input)

    assert "10185,13797" === result
  end
end
