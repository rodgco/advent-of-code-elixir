defmodule Advent.Year2024.Day20Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day20
  @moduletag :"y2024.d20"
  @moduletag :y2024

  @tag :"y2024.d20.p1"
  test "part1" do
    input = """
    ###############
    #...#...#.....#
    #.#.#.#.#.###.#
    #S#...#.#.#...#
    #######.#.#.###
    #######.#.#...#
    #######.#.###.#
    ###..E#...#...#
    ###.#######.###
    #...###...#...#
    #.#####.#.###.#
    #.#...#.#.#...#
    #.#.#.#.#.#.###
    #...#...#...###
    ###############
    """

    result = solve(input, 2, 64)

    assert 1 === result
  end

  @tag :"y2024.d20.p2"
  test "part2" do
    input = """
    """

    result = part2(input)

    assert result
  end
end
