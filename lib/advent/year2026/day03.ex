defmodule Advent.Year2026.Day03 do
  import Bitwise

  @doc """
  Counts how many grid-aligned squares have a tree at each of their corners.
  """
  def part1(input) do
    {_trees, rows, _width, _height} = parse_input(input)

    count_grid_squares(rows)
  end

  @doc """
  Counts squares at any rotation that have a tree at each of their corners.
  """
  def part2(input) do
    {trees, rows, width, height} = parse_input(input)

    trees
    |> count_rotated_squares(rows, width, height)
    |> div(4)
  end

  # Each row of trees is a bitmask of its columns, so for a pair of rows we only
  # need to look for two columns that are `dy` apart and set in both rows.
  defp count_grid_squares(rows) do
    height = tuple_size(rows)

    for y1 <- 0..(height - 1), y2 <- (y1 + 1)..(height - 1)//1, reduce: 0 do
      acc ->
        dy = y2 - y1
        shared = band(elem(rows, y1), elem(rows, y2))

        acc + popcount(band(shared, shared >>> dy))
    end
  end

  # Every square is found four times, once per side, by rotating each possible
  # side (the pair of trees) a quarter turn to find the opposite two corners.
  defp count_rotated_squares(trees, rows, width, height) do
    Enum.reduce(trees, 0, fn {x1, y1}, acc ->
      Enum.reduce(trees, acc, fn {x2, y2}, acc ->
        dx = x2 - x1
        dy = y2 - y1

        cond do
          dx == 0 and dy == 0 ->
            acc

          tree?(rows, width, height, x2 - dy, y2 + dx) and
              tree?(rows, width, height, x1 - dy, y1 + dx) ->
            acc + 1

          true ->
            acc
        end
      end)
    end)
  end

  defp tree?(rows, width, height, x, y) when x in 0..(width - 1)//1 and y in 0..(height - 1)//1,
    do: band(elem(rows, y), 1 <<< x) != 0

  defp tree?(_rows, _width, _height, _x, _y), do: false

  defp popcount(bits), do: bits |> Integer.digits(2) |> Enum.sum()

  defp parse_input(input) do
    lines = String.split(input, "\n", trim: true)
    rows = lines |> Enum.map(&row_mask/1) |> List.to_tuple()

    width = lines |> Enum.map(&String.length/1) |> Enum.max()
    height = tuple_size(rows)

    trees =
      for y <- 0..(height - 1),
          x <- 0..(width - 1),
          band(elem(rows, y), 1 <<< x) != 0,
          do: {x, y}

    {trees, rows, width, height}
  end

  defp row_mask(row) do
    row
    |> String.to_charlist()
    |> Enum.with_index()
    |> Enum.reduce(0, fn
      {?#, column}, mask -> bor(mask, 1 <<< column)
      {_ground, _column}, mask -> mask
    end)
  end
end
