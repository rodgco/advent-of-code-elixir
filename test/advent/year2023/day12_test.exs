defmodule Advent.Year2023.Day12Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day12
  @moduletag :"y2023.d12"
  @moduletag :y2023

  @tag :"y2023.d12.p1"
  test "part1" do
    input = """
    ???.### 1,1,3
    .??..??...?##. 1,1,3
    ?#?#?#?#?#?#?#? 1,3,1,6
    ????.#...#... 4,1,1
    ????.######..#####. 1,6,5
    ?###???????? 3,2,1
    """

    result = part1(input)

    assert 21 === result
  end

  @tag :"y2023.d12.p2"
  test "part2" do
    input = """
    ???.### 1,1,3
    .??..??...?##. 1,1,3
    ?#?#?#?#?#?#?#? 1,3,1,6
    ????.#...#... 4,1,1
    ????.######..#####. 1,6,5
    ?###???????? 3,2,1
    """

    result = part2(input)

    assert 525_152 === result
  end
end
