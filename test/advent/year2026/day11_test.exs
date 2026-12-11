defmodule Advent.Year2026.Day11Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day11

  @moduletag :"y2026.d11"
  @moduletag :y2026

  @example """
  acc = acc + 48 if acc < 460
  acc = 1538 - acc
  acc = 2109 - acc if acc > 1055
  acc = acc + 513
  acc = acc + -8 if acc > 1554
  acc = 3937 - acc
  acc = 4773 - acc if acc > 2385
  acc = acc + 1 if acc > 2380
  acc = 4765 - acc if acc < 2382
  acc = acc + -1 if acc < 2384
  acc = 4769 - acc if acc < 2385
  acc = acc + -359
  """

  @tag :"y2026.d11.p1"
  test "part1" do
    assert 3545 === part1(@example)
  end

  @tag :"y2026.d11.p2"
  test "part2" do
    assert 40 === part2(@example)
  end
end
