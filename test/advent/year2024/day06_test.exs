defmodule Advent.Year2024.Day06Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day06
  @moduletag :"y2024.d06"
  @moduletag :y2024

  @example """
  ....#.....
  .........#
  ..........
  ..#.......
  .......#..
  ..........
  .#..^.....
  ........#.
  #.........
  ......#...
  """

  @tag :"y2024.d06.p1"
  test "part1" do
    result = part1(@example)

    assert 41 === result
  end

  @tag :"y2024.d06.p2"
  test "part2" do
    result = part2(@example)

    assert 6 === result
  end
end
