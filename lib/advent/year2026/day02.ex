defmodule Advent.Year2026.Day02 do
  # Waypoints repeat in a cycle of six colors.
  @colors %{?r => 0, ?o => 1, ?y => 2, ?g => 3, ?b => 4, ?v => 5}

  @doc """
  Returns the total distance travelled by the robot.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.reduce({0, 0}, fn color, {position, distance} ->
      step = distance_to(position, color)
      {rem(position + step, 6), distance + step}
    end)
    |> elem(1)
  end

  def part2(input) do
    input
  end

  # Distance to the very next waypoint of the given color, which is always at
  # least one waypoint ahead of the robot.
  defp distance_to(position, color) do
    case Integer.mod(color - position, 6) do
      0 -> 6
      step -> step
    end
  end

  defp parse_input(input) do
    input
    |> String.trim()
    |> String.to_charlist()
    |> Enum.map(&Map.fetch!(@colors, &1))
  end
end
