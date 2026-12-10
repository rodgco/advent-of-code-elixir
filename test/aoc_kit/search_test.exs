defmodule AocKit.SearchTest do
  use ExUnit.Case, async: true
  doctest AocKit.Search

  alias AocKit.{Grid, Search}

  test "distances is a multi-source breadth first search" do
    line = Grid.parse(".....")

    assert Search.distances(0, fn n -> if n < 4, do: [n + 1], else: [] end) ==
             %{0 => 0, 1 => 1, 2 => 2, 3 => 3, 4 => 4}

    # two sources on a line of grid cells
    assert Search.distances([{0, 0}, {4, 0}], &Grid.neighbours(line, &1)) ==
             %{{0, 0} => 0, {4, 0} => 0, {1, 0} => 1, {3, 0} => 1, {2, 0} => 2}
  end

  test "count_within handles the parity rule of stepping puzzles" do
    distances = Map.new(0..10, fn n -> {{n, 0}, n} end)

    assert Search.count_within(distances, 4) == 3
    assert Search.count_within(distances, 4, parity: :any) == 5
  end

  test "dijkstra prefers cheaper longer routes" do
    expand = fn
      :start -> [{:a, 1}, {:b, 10}]
      :a -> [{:b, 1}]
      _ -> []
    end

    assert Search.dijkstra(:start, expand) == %{start: 0, a: 1, b: 2}
  end

  test "flood and components find regions" do
    neighbours = fn
      1 -> [2]
      2 -> [1, 3]
      3 -> [2]
      n -> [n]
    end

    assert Search.flood(2, neighbours) == MapSet.new([1, 2, 3])

    assert Search.components([1, 2, 3, 4, 5], fn n ->
             if n == 4, do: [5], else: if(n == 5, do: [4], else: neighbours.(n))
           end) ==
             [MapSet.new([1, 2, 3]), MapSet.new([4, 5])]
  end

  test "longest_path explores every simple path" do
    edges = %{
      :a => [{:b, 1}, {:c, 2}],
      :b => [{:c, 100}],
      :c => []
    }

    assert Search.longest_path(edges, :a, :c) == 101
    assert Search.longest_path(edges, :c, :a) == nil
  end

  test "cycle reports the prefix and the period" do
    # 2023 day 14 style: a state machine that settles into a loop
    assert Search.cycle(0, fn n -> if n < 3, do: n + 1, else: 3 + rem(n - 3 + 1, 4) end) == {3, 4}
  end
end
