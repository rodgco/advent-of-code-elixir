defmodule Advent.Year2024.Day14 do
  @doc """
  Safety factor after 100 seconds.
  """
  def part1(input), do: safety_factor(input, 100, {101, 103})

  def part2(input) do
    input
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
