defmodule Advent.Year2024.Day22Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day22
  @moduletag :"y2024.d22"
  @moduletag :y2024

  @tag :"y2024.d22.p1"
  test "part1" do
    input = """
    1
    10
    100
    2024
    """

    result = part1(input)

    assert 37_327_623 === result
  end

  @tag :"y2024.d22.p2"
  test "part2" do
    input = """
    1
    2
    3
    2024
    """

    result = part2(input)

    assert 23 === result
  end
end
