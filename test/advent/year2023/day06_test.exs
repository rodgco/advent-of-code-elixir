defmodule Advent.Year2023.Day06Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day06
  @moduletag :"y2023.d06"
  @moduletag :y2023

  @tag :"y2023.d06.p1"
  test "part1" do
    input = """
    Time:      7  15   30
    Distance:  9  40  200
    """

    result = part1(input)

    assert 288 === result
  end

  @tag :"y2023.d06.p2"
  test "part2" do
    input = """
    Time:      7  15   30
    Distance:  9  40  200
    """

    result = part2(input)

    assert 71503 === result
  end
end
