defmodule Advent.Year2023.Day01Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day01
  @moduletag :"y2023.d01"
  @moduletag :y2023

  @tag :"y2023.d01.p1"
  test "part1" do
    input = """
    1abc2
    pqr3stu8vwx
    a1b2c3d4e5f
    treb7uchet
    """

    assert 142 === part1(input)
  end

  @tag :"y2023.d01.p2"
  test "part2" do
    input = """
    two1nine
    eightwothree
    abcone2threexyz
    xtwone3four
    4nineeightseven2
    zoneight234
    7pqrstsixteen
    """

    assert 281 === part2(input)
  end
end
