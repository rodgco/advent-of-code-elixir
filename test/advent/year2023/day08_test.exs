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
end
