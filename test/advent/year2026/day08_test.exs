defmodule Advent.Year2026.Day08Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day08
  @moduletag :"y2026.d08"
  @moduletag :y2026

  @tag :"y2026.d08.p1"
  test "part1" do
    input = """
    Seed: abcde
    Password start: 60
    Password length: 8
    """

    result = part1(input)

    assert "dceacbed" === result
  end

  @tag :"y2026.d08.p2"
  test "part2" do
    input = """
    Seed: abcde
    Password start: 60
    Password length: 8
    """

    result = part2(input)

    assert "edebcaac" === result
  end
end
