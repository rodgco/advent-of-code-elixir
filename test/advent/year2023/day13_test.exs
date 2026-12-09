defmodule Advent.Year2023.Day13Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day13
  @moduletag :"y2023.d13"
  @moduletag :y2023

  @tag :"y2023.d13.p1"
  test "part1" do
    input = """
    #.##..##.
    ..#.##.#.
    ##......#
    ##......#
    ..#.##.#.
    ..##..##.
    #.#.##.#.

    #...##..#
    #....#..#
    ..##..###
    #####.##.
    #####.##.
    ..##..###
    #....#..#
    """

    result = part1(input)

    assert 405 === result
  end

  @tag :"y2023.d13.p2"
  test "part2" do
    input = """
    #.##..##.
    ..#.##.#.
    ##......#
    ##......#
    ..#.##.#.
    ..##..##.
    #.#.##.#.

    #...##..#
    #....#..#
    ..##..###
    #####.##.
    #####.##.
    ..##..###
    #....#..#
    """

    result = part2(input)

    assert 400 === result
  end
end
