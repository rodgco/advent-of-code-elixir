defmodule Advent.Year2023.Day16Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day16
  @moduletag :"y2023.d16"
  @moduletag :y2023

  @example """
  .|...\\....
  |.-.\\.....
  .....|-...
  ........|.
  ..........
  .........\\
  ..../.\\\\..
  .-.-/..|..
  .|....-|.\\
  ..//.|....
  """

  @tag :"y2023.d16.p1"
  test "part1" do
    assert 46 === part1(@example)
  end

  @tag :"y2023.d16.p2"
  test "part2" do
    assert 51 === part2(@example)
  end
end
