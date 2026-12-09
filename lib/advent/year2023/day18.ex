defmodule Advent.Year2023.Day18 do
  alias AocKit.Parse

  @directions %{"R" => {1, 0}, "L" => {-1, 0}, "U" => {0, -1}, "D" => {0, 1}}

  @doc """
  Cubic metres of lava the lagoon can hold from the plain dig plan.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn {direction, distance, _colour} -> {direction, distance} end)
    |> capacity()
  end

  # Shoelace for the area, plus Pick's theorem for the boundary.
  defp capacity(steps) do
    {vertices, perimeter} = polygon(steps, {0, 0}, [{0, 0}], 0)

    area =
      vertices
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [{x1, y1}, {x2, y2}] -> x1 * y2 - x2 * y1 end)
      |> Enum.sum()
      |> abs()
      |> div(2)

    area + div(perimeter, 2) + 1
  end

  defp polygon([], _position, vertices, perimeter), do: {vertices, perimeter}

  defp polygon([{direction, distance} | steps], {x, y}, vertices, perimeter) do
    {dx, dy} = Map.fetch!(@directions, direction)
    next = {x + dx * distance, y + dy * distance}

    polygon(steps, next, [next | vertices], perimeter + distance)
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line ->
      [direction, distance, colour] = Regex.run(~r/^(\w) (\d+) \((#[0-9a-f]+)\)/, line) |> tl()
      {direction, String.to_integer(distance), colour}
    end)
  end

  @doc """
  Same, but reading the distance and direction out of the colour codes.
  """
  @colours %{"0" => "R", "1" => "D", "2" => "L", "3" => "U"}
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(fn {_direction, _distance, colour} ->
      hex = String.replace_prefix(colour, "#", "")
      {direction, distance} = split_colour(hex)
      {direction, distance}
    end)
    |> capacity()
  end

  # The last digit of the colour is the direction, the rest the distance.
  defp split_colour(hex) do
    {distance, direction} = String.split_at(hex, -1)
    {Map.fetch!(@colours, direction), String.to_integer(distance, 16)}
  end
end
