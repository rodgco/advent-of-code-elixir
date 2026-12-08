defmodule Advent.Year2024.Day09Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day09
  @moduletag :"y2024.d09"
  @moduletag :y2024

  @tag :"y2024.d09.p1"
  test "part1" do
    input = "2333133121414131402"

    result = part1(input)

    assert 1928 === result
  end

  @tag :"y2024.d09.p2"
  test "part2" do
    input = "2333133121414131402"

    result = part2(input)

    assert result
  end
end
