defmodule Advent.Year2023.Day22Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day22
  @moduletag :"y2023.d22"
  @moduletag :y2023

  @tag :"y2023.d22.p1"
  test "part1" do
    input = """
    1,0,1~1,2,1
    0,0,2~2,0,2
    0,2,3~2,2,3
    0,0,4~0,2,4
    2,0,5~2,2,5
    0,1,6~2,1,6
    1,1,8~1,1,9
    """

    result = part1(input)

    assert 5 === result
  end

  @tag :"y2023.d22.p2"
  test "part2" do
    input = """
    1,0,1~1,2,1
    0,0,2~2,0,2
    0,2,3~2,2,3
    0,0,4~0,2,4
    2,0,5~2,2,5
    0,1,6~2,1,6
    1,1,8~1,1,9
    """

    result = part2(input)

    assert 7 === result
  end
end
