defmodule Advent.Year2026.Day09Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day09

  @moduletag :"y2026.d09"
  @moduletag :y2026

  @example """
  ...#..
  ......
  F...F.
  L..7..
  ......
  ...#..
  """

  @tiny """
  F-7
  |#|
  L-J
  """

  @larger """
  ..........
  .|.F..|...
  ..|....-..
  ...L.F-..J
  L...#...-.
  .....-...|
  ..7#L..|..
  |.........
  ..||..-.-.
  ..........
  """

  @tag :"y2026.d09.p1"
  test "part1" do
    assert 290_521 === part1(@example)
    assert 50_104 === part1(@tiny)
    assert 1_853_455 === part1(@larger)
  end

  @tag :"y2026.d09.p2"
  test "part2" do
    assert 50_104 === part2(@tiny)
    assert 662_985 === part2(@example)
    assert 2_663_193 === part2(@larger)
  end
end
