defmodule Advent.Year2026.Day06Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day06
  @moduletag :"y2026.d06"
  @moduletag :y2026

  @tag :"y2026.d06.p1"
  test "part1" do
    input = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    result = part1(input)

    assert 6 === result
  end

  @tag :"y2026.d06.p2"
  test "part2" do
    input = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    anchors = [{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}]

    assert {12, 22} === place(input, anchors, 7)
  end
end
