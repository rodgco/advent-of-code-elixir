defmodule Advent.Year2024.Day10 do
  alias AocKit.Grid

  @doc """
  Sums the scores of all trailheads.
  """
  def part1(input) do
    grid = parse_input(input)

    grid
    |> Grid.find_all(0)
    |> Enum.map(fn trailhead -> trailhead |> peaks(grid) |> MapSet.new() |> MapSet.size() end)
    |> Enum.sum()
  end

  @doc """
  Sums the ratings of all trailheads: the number of distinct trails from each.
  """
  def part2(input) do
    grid = parse_input(input)

    grid
    |> Grid.find_all(0)
    |> Enum.map(fn trailhead -> trailhead |> peaks(grid) |> length() end)
    |> Enum.sum()
  end

  # Every peak reachable by walking uphill one step at a time.
  defp peaks(position, grid) do
    case Grid.at(grid, position) do
      9 ->
        [position]

      height ->
        grid
        |> Grid.neighbours(position)
        |> Enum.filter(&(Grid.at(grid, &1) == height + 1))
        |> Enum.flat_map(&peaks(&1, grid))
    end
  end

  defp parse_input(input) do
    Grid.parse(input,
      cells: fn
        "." -> nil
        height -> String.to_integer(height)
      end
    )
  end
end
