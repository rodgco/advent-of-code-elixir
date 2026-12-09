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
end
