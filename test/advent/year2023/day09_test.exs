defmodule Advent.Year2023.Day09Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day09
  @moduletag :"y2023.d09"
  @moduletag :y2023

  @tag :"y2023.d09.p1"
  test "part1" do
    input = """
    0 3 6 9 12 15
    1 3 6 10 15 21
    10 13 16 21 30 45
    """

    result = part1(input)

    assert 114 === result
  end

  @tag :"y2023.d09.p2"
  test "part2" do
    input = """
    0 3 6 9 12 15
    1 3 6 10 15 21
    10 13 16 21 30 45
    """

    result = part2(input)

    assert 2 === result
  end
end
