defmodule Advent.Year2023.Day07Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day07
  @moduletag :"y2023.d07"
  @moduletag :y2023

  @tag :"y2023.d07.p1"
  test "part1" do
    input = """
    32T3K 765
    T55J5 684
    KK677 28
    KTJJT 220
    QQQJA 483
    """

    result = part1(input)

    assert 6440 === result
  end
end
