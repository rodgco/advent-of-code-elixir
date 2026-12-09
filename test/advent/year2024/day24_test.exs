defmodule Advent.Year2024.Day24Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day24
  @moduletag :"y2024.d24"
  @moduletag :y2024

  @tag :"y2024.d24.p1"
  test "part1" do
    input = """
    x00: 1
    x01: 1
    x02: 1
    y00: 0
    y01: 1
    y02: 0

    x00 AND y00 -> z00
    x01 XOR y01 -> z01
    x02 OR y02 -> z02
    """

    result = part1(input)

    assert 4 === result
  end

  @tag :"y2024.d24.p2"
  test "part2" do
    input = """
    """

    result = part2(input)

    assert result
  end
end
