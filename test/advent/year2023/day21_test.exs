defmodule Advent.Year2023.Day21Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day21
  @moduletag :"y2023.d21"
  @moduletag :y2023

  @example """
  ...........
  .....###.#.
  .###.##..#.
  ..#.#...#..
  ....#.#....
  .##..S####.
  .##..#...#.
  .......##..
  .##.#.####.
  .##..##.##.
  ...........
  """

  @tag :"y2023.d21.p1"
  test "part1 on six steps" do
    assert 16 === reachable(@example, 6)
  end
end
