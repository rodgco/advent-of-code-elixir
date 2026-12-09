defmodule Advent.Year2024.Day14 do
  @doc """
  Safety factor after 100 seconds.
  """
  def part1(input), do: safety_factor(input, 100, {101, 103})

  @doc """
  The first second at which no two robots share a tile, which is when they draw
  the Easter egg picture.
  """
  def part2(input), do: first_clear_second(input, {101, 103})

  @doc false
  def first_clear_second(input, {width, height} = bounds) do
    robots = parse_input(input)

    Enum.find(1..(width * height), fn seconds ->
      positions = Enum.map(robots, &position(&1, seconds, bounds))
      length(Enum.uniq(positions)) == length(positions)
    end)
  end

  @doc false
  def safety_factor(input, seconds, {width, height}) do
    input
    |> parse_input()
    |> Enum.map(&position(&1, seconds, {width, height}))
    |> Enum.frequencies_by(&quadrant(&1, {width, height}))
    |> Map.delete(:middle)
    |> Map.values()
    |> Enum.product()
  end

  defp position(%{position: {x, y}, velocity: {dx, dy}}, seconds, {width, height}) do
    {Integer.mod(x + dx * seconds, width), Integer.mod(y + dy * seconds, height)}
  end

  defp quadrant({x, y}, {width, height}) do
    middle_x = div(width, 2)
    middle_y = div(height, 2)

    cond do
      x == middle_x or y == middle_y -> :middle
      x < middle_x and y < middle_y -> :top_left
      x > middle_x and y < middle_y -> :top_right
      x < middle_x and y > middle_y -> :bottom_left
      true -> :bottom_right
    end
  end

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [px, py, vx, vy] =
        Regex.scan(~r/-?\d+/, line) |> Enum.map(fn [n] -> String.to_integer(n) end)

      %{position: {px, py}, velocity: {vx, vy}}
    end)
  end
end
