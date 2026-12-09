defmodule Advent.Year2023.Day20Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day20
  @moduletag :"y2023.d20"
  @moduletag :y2023

  @tag :"y2023.d20.p1"
  test "part1" do
    input = """
    broadcaster -> a, b, c
    %a -> b
    %b -> c
    %c -> inv
    &inv -> a
    """

    result = part1(input)

    assert 32_000_000 === result

    input = """
    broadcaster -> a
    %a -> inv, con
    &inv -> b
    %b -> con
    &con -> output
    """

    result = part1(input)

    assert 11_687_500 === result
  end
end
