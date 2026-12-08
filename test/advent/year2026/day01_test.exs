defmodule Advent.Year2026.Day01Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day01
  @moduletag :"y2026.d01"
  @moduletag :y2026

  @tag :"y2026.d01.p1"
  test "part1" do
    input = """
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """

    result = part1(input)

    assert 186_276 === result
  end

  @tag :"y2026.d01.p2"
  test "part2" do
    input = """
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """

    result = part2(input)

    assert 193_050 === result
  end
end
