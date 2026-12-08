defmodule Advent.Year2024.Day12Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day12
  @moduletag :"y2024.d12"
  @moduletag :y2024

  @tag :"y2024.d12.p1"
  test "part1" do
    input = """
    AAAA
    BBCD
    BBCC
    EEEC
    """

    result = part1(input)

    assert 140 === result
  end

  @tag :"y2024.d12.p2"
  test "part2" do
    input = """
    AAAA
    BBCD
    BBCC
    EEEC
    """

    result = part2(input)

    assert 80 === result
  end

  @tag :"y2024.d12.p2"
  test "part2 counts sides of holes" do
    input = """
    AAAAAA
    AAABBA
    AAABBA
    ABBAAA
    ABBAAA
    AAAAAA
    """

    result = part2(input)

    assert 368 === result
  end
end
