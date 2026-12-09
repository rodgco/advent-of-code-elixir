defmodule Advent.Year2024.Day15Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day15
  @moduletag :"y2024.d15"
  @moduletag :y2024

  @tag :"y2024.d15.p1"
  test "part1" do
    input = """
    ########
    #..O.O.#
    ##@.O..#
    #...O..#
    #.#.O..#
    #...O..#
    #......#
    ########

    <^^>>>vv<v>>v<<
    """

    result = part1(input)

    assert 2028 === result
  end

  @tag :"y2024.d15.p2"
  test "part2" do
    input = """
    #######
    #...#.#
    #.....#
    #..OO@#
    #..O..#
    #.....#
    #######

    <vv<<^^<<^^
    """

    result = part2(input)

    assert 618 === result
  end
end
