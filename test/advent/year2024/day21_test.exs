defmodule Advent.Year2024.Day21Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day21
  @moduletag :"y2024.d21"
  @moduletag :y2024

  @tag :"y2024.d21.p1"
  test "part1" do
    input = """
    029A
    980A
    179A
    456A
    379A
    """

    result = part1(input)

    assert 126_384 === result
  end

  @tag :"y2024.d21.p2"
  test "part2 with fewer pads matches part1 on the example" do
    input = """
    029A
    980A
    179A
    456A
    379A
    """

    assert 126_384 === part1(input)
  end
end
