defmodule Advent.Year2024.Day17Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day17
  @moduletag :"y2024.d17"
  @moduletag :y2024

  @tag :"y2024.d17.p1"
  test "part1" do
    input = """
    Register A: 729
    Register B: 0
    Register C: 0

    Program: 0,1,5,4,3,0
    """

    result = part1(input)

    assert "4,6,3,5,6,3,5,2,1,0" === result
  end

  @tag :"y2024.d17.p2"
  test "part2" do
    input = """
    Register A: 2024
    Register B: 0
    Register C: 0

    Program: 0,3,5,4,3,0
    """

    result = part2(input)

    assert 117_440 === result
  end
end
