defmodule Advent.Year2026.Day12Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day12

  @moduletag :"y2026.d12"
  @moduletag :y2026

  @example """
  Room "T":

  92tt9
  2929t
  TTt2T
  ttt29
  99t9t

  ##.##
  ##..#
  ..#..
  #...#
  ##.##

  Room "t":

  t9tt9
  9t2tt
  t9t9t
  tt22t
  9tt29

  ##.##
  ##..#
  ..#..
  #..##
  ##.##

  Room "9":

  92229
  ttt9t
  t2ttt
  t9t29
  9tt9t

  ##.##
  ###.#
  ..#..
  #.###
  ##.##

  Room "2":

  92299
  222t2
  222t2
  9t222
  29229

  ##.##
  #..##
  ..#..
  ##..#
  ##.##
  """

  @tag :"y2026.d12.p1"
  test "part1" do
    assert 19_472_200 === part1(@example)
  end

  @tag :"y2026.d12.p2"
  test "part2" do
    assert 0 === part2(@example)
  end
end
