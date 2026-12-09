defmodule Advent.Year2023.Day24 do
  @low 200_000_000_000_000
  @high 400_000_000_000_000

  @doc """
  Hailstone pairs that cross inside the test area, in the future.
  """
  def part1(input), do: pairs_inside(input, @low, @high)

  @doc false
  def pairs_inside(input, low, high) do
    input
    |> parse_input()
    |> pairs()
    |> Enum.count(fn {first, second} -> crosses_inside?(first, second, low, high) end)
  end

  defp crosses_inside?(
         %{position: {fx, fy, _}, velocity: {fvx, fvy, _}},
         %{position: {sx, sy, _}, velocity: {svx, svy, _}},
         low,
         high
       ) do
    denominator = fvx * svy - fvy * svx

    if denominator == 0 do
      false
    else
      {ox, oy} = {sx - fx, sy - fy}
      sign = if denominator > 0, do: 1, else: -1
      denominator = abs(denominator)

      first_time = sign * (ox * svy - oy * svx)
      second_time = sign * (ox * fvy - oy * fvx)

      first_time >= 0 and second_time >= 0 and
        inside?(fx, fy, fvx, fvy, first_time, denominator, low, high) and
        inside?(sx, sy, svx, svy, second_time, denominator, low, high)
    end
  end

  # Exact integers: the crossing is at position + numerator / denominator.
  defp inside?(px, py, vx, vy, numerator, denominator, low, high) do
    (px - low) * denominator + numerator * vx >= 0 and
      (high - px) * denominator - numerator * vx >= 0 and
      (py - low) * denominator + numerator * vy >= 0 and
      (high - py) * denominator - numerator * vy >= 0
  end

  defp pairs([]), do: []
  defp pairs([first | rest]), do: Enum.map(rest, &{first, &1}) ++ pairs(rest)

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [px, py, pz, vx, vy, vz] =
        ~r/-?\d+/
        |> Regex.scan(line)
        |> Enum.map(fn [number] -> String.to_integer(number) end)

      %{position: {px, py, pz}, velocity: {vx, vy, vz}}
    end)
  end

  def part2(input) do
    input
  end
end
