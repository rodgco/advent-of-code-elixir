defmodule Advent.Year2024.Day11Test do
  use ExUnit.Case
  import Elixir.Advent.Year2024.Day11
  @moduletag :"y2024.d11"
  @moduletag :y2024

  @tag :"y2024.d11.p1"
  test "part1" do
    assert 55_312 === part1("125 17")
  end

  @tag :"y2024.d11.p2"
  test "blinking six times on the example" do
    assert 22 === blink_times("125 17", 6)
  end

  @tag :"y2024.d11.p2"
  test "many blinks agree with the example's 25 blink count" do
    assert 55_312 === blink_times("125 17", 25)
  end
end
