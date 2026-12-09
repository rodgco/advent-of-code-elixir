defmodule Advent.Year2024.Day19Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day19
  @moduletag :"y2024.d19"
  @moduletag :y2024

  @tag :"y2024.d19.p1"
  test "part1" do
    input = """
    r, wr, b, g, bwu, rb, gb, br

    brwrr
    bggr
    gbbr
    rrbgbr
    ubwu
    bwurrg
    brgr
    bbrgwb
    """

    result = part1(input)

    assert 6 === result
  end

  @tag :"y2024.d19.p2"
  test "part2" do
    input = """
    r, wr, b, g, bwu, rb, gb, br

    brwrr
    bggr
    gbbr
    rrbgbr
    ubwu
    bwurrg
    brgr
    bbrgwb
    """

    result = part2(input)

    assert 16 === result
  end
end
