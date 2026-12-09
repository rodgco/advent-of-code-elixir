defmodule Advent.Year2023.Day15Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day15
  @moduletag :"y2023.d15"
  @moduletag :y2023

  @tag :"y2023.d15.p1"
  test "part1" do
    input = "rn=1,cm-,qp=3,cm=2,qp-,pc=4,ot=9,ab=5,pc-,pc=6,ot=7"

    result = part1(input)

    assert 1320 === result
  end

  @tag :"y2023.d15.p2"
  test "part2" do
    input = "rn=1,cm-,qp=3,cm=2,qp-,pc=4,ot=9,ab=5,pc-,pc=6,ot=7"

    result = part2(input)

    assert 145 === result
  end
end
