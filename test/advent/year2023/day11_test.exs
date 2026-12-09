defmodule Advent.Year2023.Day11Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day11
  @moduletag :"y2023.d11"
  @moduletag :y2023

  @tag :"y2023.d11.p1"
  test "part1" do
    input = """
    ...#......
    .......#..
    #.........
    ..........
    ......#...
    .#........
    .........#
    ..........
    .......#..
    #...#.....
    """

    result = part1(input)

    assert 374 === result
  end
end
