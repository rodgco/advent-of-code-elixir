defmodule Advent.Year2024.Day10Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day10
  @moduletag :"y2024.d10"
  @moduletag :y2024

  @tag :"y2024.d10.p1"
  test "part1" do
    input = """
    89010123
    78121874
    87430965
    96549874
    45678903
    32019012
    01329801
    10456732
    """

    result = part1(input)

    assert 36 === result
  end

  @tag :"y2024.d10.p2"
  test "part2" do
    input = """
    """

    result = part2(input)

    assert result
  end
end
