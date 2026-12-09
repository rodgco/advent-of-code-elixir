defmodule Advent.Year2023.Day08Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day08
  @moduletag :"y2023.d08"
  @moduletag :y2023

  @tag :"y2023.d08.p1"
  test "part1" do
    input = """
    RL

    AAA = (BBB, CCC)
    BBB = (DDD, EEE)
    CCC = (ZZZ, GGG)
    DDD = (DDD, DDD)
    EEE = (EEE, EEE)
    GGG = (GGG, GGG)
    ZZZ = (ZZZ, ZZZ)
    """

    result = part1(input)

    assert 2 === result

    input = """
    LLR

    AAA = (BBB, BBB)
    BBB = (AAA, ZZZ)
    ZZZ = (ZZZ, ZZZ)
    """

    result = part1(input)

    assert 6 === result
  end

  @tag :"y2023.d08.p2"
  test "part2" do
    input = """
    LR

    11A = (11B, XXX)
    11B = (XXX, 11Z)
    11Z = (11B, XXX)
    22A = (22B, XXX)
    22B = (22C, 22C)
    22C = (22Z, 22Z)
    22Z = (22B, 22B)
    XXX = (XXX, XXX)
    """

    result = part2(input)

    assert 6 === result
  end
end
