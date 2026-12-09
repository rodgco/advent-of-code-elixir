defmodule Advent.Year2024.Day16Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day16
  @moduletag :"y2024.d16"
  @moduletag :y2024

  @tag :"y2024.d16.p1"
  test "part1" do
    input = """
    ###############
    #.......#....E#
    #.#.###.#.###.#
    #.....#.#...#.#
    #.###.#####.#.#
    #.#.#.......#.#
    #.#.#####.###.#
    #...........#.#
    ###.#.#####.#.#
    #...#.....#.#.#
    #.#.#.###.#.#.#
    #.....#...#.#.#
    #.###.#.#.#.#.#
    #S..#.....#...#
    ###############
    """

    result = part1(input)

    assert 7036 === result
  end

  @tag :"y2024.d16.p2"
  test "part2" do
    input = """
    """

    result = part2(input)

    assert result
  end
end
