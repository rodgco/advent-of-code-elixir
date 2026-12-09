defmodule Advent.Year2024.Day18Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day18
  @moduletag :"y2024.d18"
  @moduletag :y2024

  @tag :"y2024.d18.p1"
  test "part1" do
    input = """
    5,4
    4,2
    4,5
    3,0
    2,1
    6,3
    2,4
    1,5
    0,6
    3,3
    2,6
    5,1
    1,2
    5,5
    2,5
    6,5
    1,4
    0,4
    6,4
    1,1
    6,1
    1,0
    0,5
    1,6
    2,0
    """

    result = shortest_path(parse_input(input), 12, 6)

    assert 22 === result
  end

  @tag :"y2024.d18.p2"
  test "the example's blocking byte is the 21st" do
    bytes = [
      {5, 4},
      {4, 2},
      {4, 5},
      {3, 0},
      {2, 1},
      {6, 3},
      {2, 4},
      {1, 5},
      {0, 6},
      {3, 3},
      {2, 6},
      {5, 1},
      {1, 2},
      {5, 5},
      {2, 5},
      {6, 5},
      {1, 4},
      {0, 4},
      {6, 4},
      {1, 1},
      {6, 1}
    ]

    assert nil === shortest_path(bytes, 21, 6)
    refute nil === shortest_path(bytes, 20, 6)
  end
end
