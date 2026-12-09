defmodule Advent.Year2023.Day10Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day10
  @moduletag :"y2023.d10"
  @moduletag :y2023

  @tag :"y2023.d10.p1"
  test "part1" do
    input = """
    .....
    .S-7.
    .|.|.
    .L-J.
    .....
    """

    result = part1(input)

    assert 4 === result

    input = """
    ..F7.
    .FJ|.
    SJ.L7
    |F--J
    LJ...
    """

    result = part1(input)

    assert 8 === result
  end

  @tag :"y2023.d10.p2"
  test "part2" do
    input = """
    .....
    .S-7.
    .|.|.
    .L-J.
    .....
    """

    result = part2(input)

    assert 1 === result
  end
end
