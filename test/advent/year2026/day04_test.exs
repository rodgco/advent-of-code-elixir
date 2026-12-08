defmodule Advent.Year2026.Day04Test do
  use ExUnit.Case
  import Elixir.Advent.Year2026.Day04
  @moduletag :"y2026.d04"
  @moduletag :y2026

  @tag :"y2026.d04.p1"
  test "part1" do
    input = """
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """

    result = part1(input)

    assert 16 === result
  end
end
