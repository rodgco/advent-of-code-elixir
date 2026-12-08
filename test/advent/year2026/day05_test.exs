defmodule Advent.Year2026.Day05Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day05
  @moduletag :"y2026.d05"
  @moduletag :y2026

  @tag :"y2026.d05.p1"
  test "part1" do
    input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

    result = part1(input)

    assert 4268 === result
  end

  @tag :"y2026.d05.p2"
  test "part2" do
    input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

    result = part2(input)

    assert 35_332_647 === result
  end
end
