defmodule Advent.Year2024.Day04 do
  alias AocKit.Grid

  @doc """
  Every XMAS, in the eight orientations of the map.
  """
  def part1(input) do
    grid = Grid.parse(input)

    grid
    |> Grid.all_lines()
    |> Enum.map(fn direction_lines ->
      direction_lines
      |> Enum.map(fn line -> line |> Enum.join() |> then(&length(Regex.scan(~r/XMAS/, &1))) end)
      |> Enum.sum()
    end)
    |> Enum.sum()
  end

  @doc """
  Every X-MAS: two diagonal `MAS` shapes sharing their middle `A`.
  """
  def part2(input) do
    grid = Grid.parse(input)

    grid
    |> Grid.find_all("A")
    |> Enum.count(fn {x, y} ->
      mas?(grid, {x - 1, y - 1}, {x + 1, y + 1}) and mas?(grid, {x - 1, y + 1}, {x + 1, y - 1})
    end)
  end

  defp mas?(grid, first, second) do
    Enum.sort([Grid.at(grid, first), Grid.at(grid, second)]) == ["M", "S"]
  end
end
