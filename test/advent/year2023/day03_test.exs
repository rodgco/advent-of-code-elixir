defmodule Advent.Year2023.Day03Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day03
  @moduletag :"y2023.d03"
  @moduletag :y2023

  @tag :"y2023.d03.p1"
  test "part1" do
    input = """
    467..114..
    ...*......
    ..35..633.
    ......#...
    617*......
    .....+.58.
    ..592.....
    ......755.
    ...$.*....
    .664.598..
    """

    result = part1(input)

    assert 4361 === result
  end
end
