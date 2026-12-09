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
  test "part2 finds swapped wires of a small adder" do
    input = """
    x00: 0
    x01: 0
    x02: 0
    y00: 0
    y01: 0
    y02: 0

    x00 XOR y00 -> z00
    x00 AND y00 -> c00
    x01 XOR y01 -> s01
    s01 XOR c00 -> m01
    s01 AND c00 -> z01
    x01 AND y01 -> a01
    a01 OR m01 -> c01
    x02 XOR y02 -> s02
    s02 XOR c01 -> z02
    s02 AND c01 -> m02
    x02 AND y02 -> a02
    a02 OR m02 -> z03
    """

    result = part2(input)

    assert "m01,z01" === result
  end
end
