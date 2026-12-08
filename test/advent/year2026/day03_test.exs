defmodule Advent.Year2026.Day03Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day03
  @moduletag :"y2026.d03"
  @moduletag :y2026

  @tag :"y2026.d03.p1"
  test "part1" do
    input = """
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
    """

    result = part1(input)

    assert 5 === result
  end

  @tag :"y2026.d03.p1"
  test "part1 finds every square of a solid grid" do
    input = """
    #####
    #####
    #####
    #####
    #####
    """

    result = part1(input)

    assert 30 === result
  end

  @tag :"y2026.d03.p2"
  test "part2" do
    input = """
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
    """

    result = part2(input)

    assert 5 === result
  end

  @tag :"y2026.d03.p2"
  test "part2 includes rotated squares in a solid grid" do
    input = """
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """

    result = part2(input)

    assert 196 === result
  end
end
