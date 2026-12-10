defmodule AocKit.GridTest do
  use ExUnit.Case, async: true
  doctest AocKit.Grid

  alias AocKit.Grid

  @maze """
  ..#..
  #.#.#
  .....
  """

  test "parse reads characters and keeps the shape" do
    grid = Grid.parse(@maze)

    assert Grid.width(grid) == 5
    assert Grid.height(grid) == 3
    assert Grid.size(grid) == 15
    assert Grid.at(grid, {2, 0}) == "#"
    assert Grid.at(grid, {4, 2}) == "."
  end

  test "out of bounds reads as nil, so bounds checks compose" do
    grid = Grid.parse(@maze)

    assert Grid.at(grid, {-1, 0}) == nil
    assert Grid.at(grid, {0, 3}) == nil
    refute Grid.within?(grid, {5, 0})
  end

  test "digits and custom cell converters" do
    assert Grid.parse("12\n34", cells: :digits) |> Grid.at({1, 1}) == 4

    assert Grid.parse(".#\n#.",
             cells: fn
               "." -> :open
               "#" -> :wall
             end
           )
           |> Grid.at({0, 1}) == :wall
  end

  test "neighbours are bounds checked, cardinal by default" do
    grid = Grid.parse(@maze)

    assert Grid.neighbours(grid, {0, 0}) == [{1, 0}, {0, 1}]
    assert Grid.neighbours(grid, {2, 1}) == [{2, 0}, {3, 1}, {2, 2}, {1, 1}]
    assert length(Grid.neighbours(grid, {2, 1}, diagonal: true)) == 8
  end

  test "cardinal and diagonal offsets are unbounded geometry" do
    assert Grid.cardinal({0, 0}) == [{0, -1}, {1, 0}, {0, 1}, {-1, 0}]
    assert Grid.diagonal({0, 0}) == [{1, -1}, {1, 1}, {-1, 1}, {-1, -1}]
    assert Grid.distance({0, 0}, {3, 4}) == 7
  end

  test "directions turn clockwise through all four" do
    assert Grid.move({1, 1}, :north) == {1, 0}
    assert Grid.move({1, 1}, :east) == {2, 1}
    assert Enum.reduce(1..4, :north, fn _, d -> Grid.turn_right(d) end) == :north
    assert Grid.turn_left(Grid.turn_right(:west)) == :west
  end

  test "orientations are the eight symmetries, as 2024 day 4 needs" do
    grid = Grid.parse("ab\ncd")
    oriented = Grid.orientations(grid)

    assert length(oriented) == 8
    assert oriented |> Enum.map(&Grid.to_string/1) |> Enum.uniq() |> length() == 8
    assert Grid.to_string(grid) == "ab\ncd"
    assert Grid.to_string(Grid.transpose(grid)) == "ac\nbd"
    assert Grid.to_string(Grid.flip_horizontal(grid)) == "ba\ndc"
    assert Grid.to_string(Grid.flip_vertical(grid)) == "cd\nab"
  end

  test "rows, positions and searching" do
    grid = Grid.parse(@maze)

    assert Grid.rows(grid) == [
             [".", ".", "#", ".", "."],
             ["#", ".", "#", ".", "#"],
             [".", ".", ".", ".", "."]
           ]

    assert length(Grid.positions(grid)) == 15
    assert Grid.find(grid, "#") == {2, 0}
    assert Grid.find_all(grid, "#") == [{2, 0}, {0, 1}, {2, 1}, {4, 1}]
    assert Grid.count(grid, "#") == 4
    assert Grid.find(grid, "Z") == nil
  end

  test "from_map derives bounds and put replaces a cell" do
    grid = Grid.from_map(%{{0, 0} => "#", {5, 2} => "#"})

    assert Grid.width(grid) == 6
    assert Grid.height(grid) == 3
    assert grid |> Grid.put({1, 1}, "X") |> Grid.at({1, 1}) == "X"

    assert Grid.map(grid, fn cell -> if cell == "#", do: :wall, else: :floor end)
           |> Grid.at({0, 0}) == :wall
  end
end
