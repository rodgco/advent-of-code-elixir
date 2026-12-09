defmodule Advent.Year2023.Day14Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day14
  @moduletag :"y2023.d14"
  @moduletag :y2023

  @tag :"y2023.d14.p1"
  test "part1" do
    input = """
    O....#....
    O.OO#....#
    .....##...
    OO.#O....O
    .O.....O#.
    O.#..O.#.#
    ..O..#O..O
    .......O..
    #....###..
    #OO..#....
    """

    result = part1(input)

    assert 136 === result
  end

  @tag :"y2023.d14.p2"
  test "part2" do
    input = """
    O....#....
    O.OO#....#
    .....##...
    OO.#O....O
    .O.....O#.
    O.#..O.#.#
    ..O..#O..O
    .......O..
    #....###..
    #OO..#....
    """

    result = part2(input)

    assert 64 === result
  end
end
