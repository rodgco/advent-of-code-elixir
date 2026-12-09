defmodule Advent.Year2023.Day24Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day24
  @moduletag :"y2023.d24"
  @moduletag :y2023

  @tag :"y2023.d24.p1"
  test "part1" do
    input = """
    19, 13, 30 @ -2,  1, -2
    18, 19, 22 @ -1, -1, -2
    20, 25, 34 @ -2, -2, -4
    12, 31, 28 @ -1, -2, -1
    20, 19, 15 @  1, -5, -3
    """

    result = pairs_inside(input, 7, 27)

    assert 2 === result
  end

  @tag :"y2023.d24.p2"
  test "part2" do
    input = """
    19, 13, 30 @ -2,  1, -2
    18, 19, 22 @ -1, -1, -2
    20, 25, 34 @ -2, -2, -4
    12, 31, 28 @ -1, -2, -1
    20, 19, 15 @  1, -5, -3
    """

    assert 47 === part2(input)
  end
end
