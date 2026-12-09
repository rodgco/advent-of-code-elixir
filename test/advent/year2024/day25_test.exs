defmodule Advent.Year2024.Day25Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day25
  @moduletag :"y2024.d25"
  @moduletag :y2024

  @example """
  #####
  .####
  .####
  .####
  .#.#.
  .#...
  .....

  #####
  ##.##
  .#.##
  ...##
  ...#.
  ...#.
  .....

  .....
  #....
  #....
  #...#
  #.#.#
  #.###
  #####

  .....
  .....
  #.#..
  ###..
  ###.#
  ###.#
  #####

  .....
  .....
  .....
  #....
  #.#..
  #.#.#
  #####
  """

  @tag :"y2024.d25.p1"
  test "part1" do
    assert 3 === part1(@example)
  end

  @tag :"y2024.d25.p2"
  test "part2 is the last star" do
    assert "all stars" === part2(@example)
  end
end
