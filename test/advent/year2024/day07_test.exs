defmodule Advent.Year2024.Day07Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day07
  @moduletag :"y2024.d07"
  @moduletag :y2024

  @example """
  190: 10 19
  3267: 81 40 27
  83: 17 5
  156: 15 6
  7290: 6 8 6 15
  161011: 16 10 13
  192: 17 8 14
  21037: 9 7 18 13
  292: 11 6 16 20
  """

  @tag :"y2024.d07.p1"
  test "part1" do
    assert 3749 === part1(@example)
  end

  @tag :"y2024.d07.p2"
  test "part2" do
    assert 11_387 === part2(@example)
  end
end
