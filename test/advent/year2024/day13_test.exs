defmodule Advent.Year2024.Day13Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day13
  @moduletag :"y2024.d13"
  @moduletag :y2024

  @tag :"y2024.d13.p1"
  test "part1" do
    input = """
    Button A: X+94, Y+34
    Button B: X+22, Y+67
    Prize: X=8400, Y=5400

    Button A: X+26, Y+66
    Button B: X+67, Y=21
    Prize: X=12748, Y=12176

    Button A: X+17, Y+86
    Button B: X+84, Y=37
    Prize: X=7870, Y=6450

    Button A: X+69, Y+23
    Button B: X+27, Y=71
    Prize: X=18641, Y=10279
    """

    result = part1(input)

    assert 480 === result
  end

  @tag :"y2024.d13.p2"
  test "part2" do
    input = """
    Button A: X+94, Y+34
    Button B: X+22, Y+67
    Prize: X=8400, Y=5400

    Button A: X+26, Y+66
    Button B: X+67, Y=21
    Prize: X=12748, Y=12176

    Button A: X+17, Y+86
    Button B: X+84, Y=37
    Prize: X=7870, Y=6450

    Button A: X+69, Y+23
    Button B: X+27, Y=71
    Prize: X=18641, Y=10279
    """

    result = part2(input)

    assert 875_318_608_908 === result
  end
end
