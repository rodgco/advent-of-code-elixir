defmodule Advent.Year2023.Day18Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day18
  @moduletag :"y2023.d18"
  @moduletag :y2023

  @tag :"y2023.d18.p1"
  test "part1" do
    input = """
    R 6 (#70c710)
    D 5 (#0dc571)
    L 2 (#5713f0)
    D 2 (#d2c081)
    R 2 (#59c680)
    D 2 (#411b91)
    L 5 (#8ceee2)
    U 2 (#caa173)
    L 1 (#1b58a2)
    U 2 (#caa171)
    R 2 (#7807d2)
    U 3 (#a77fa3)
    L 2 (#015232)
    U 2 (#7a21e3)
    """

    result = part1(input)

    assert 62 === result
  end

  @tag :"y2023.d18.p2"
  test "part2" do
    input = """
    R 6 (#70c710)
    D 5 (#0dc571)
    L 2 (#5713f0)
    D 2 (#d2c081)
    R 2 (#59c680)
    D 2 (#411b91)
    L 5 (#8ceee2)
    U 2 (#caa173)
    L 1 (#1b58a2)
    U 2 (#caa171)
    R 2 (#7807d2)
    U 3 (#a77fa3)
    L 2 (#015232)
    U 2 (#7a21e3)
    """

    result = part2(input)

    assert 952_408_144_115 === result
  end
end
