defmodule Advent.Year2024.Day14Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day14
  @moduletag :"y2024.d14"
  @moduletag :y2024

  @tag :"y2024.d14.p1"
  test "part1" do
    input = """
    p=0,4 v=3,-3
    p=6,3 v=-1,-3
    p=10,3 v=-1,2
    p=2,0 v=2,-1
    p=0,0 v=1,3
    p=3,0 v=-2,-2
    p=7,6 v=-1,-3
    p=3,0 v=-1,-2
    p=9,3 v=2,3
    p=7,3 v=-1,2
    p=2,4 v=2,-3
    p=9,5 v=-3,-3
    """

    result = safety_factor(input, 100, {11, 7})

    assert 12 === result
  end

  @tag :"y2024.d14.p2"
  test "part2 finds the first second where no robots overlap" do
    input = """
    p=0,0 v=1,0
    p=1,0 v=0,0
    """

    result = first_clear_second(input, {11, 7})

    assert 2 === result
  end
end
