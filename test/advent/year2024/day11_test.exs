defmodule Advent.Year2024.Day11Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day11
  @moduletag :"y2024.d11"
  @moduletag :y2024

  @tag :"y2024.d11.p1"
  test "part1" do
    input = "125 17"

    result = part1(input)

    assert 55312 === result
  end

  @tag :"y2024.d11.p2"
  test "part2" do
    input = """
    """

    result = part2(input)

    assert result
  end
end
