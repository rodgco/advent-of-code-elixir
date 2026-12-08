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

  @doc """
  Returns the total distance travelled by the robot when its instructions are
  rearranged so that every move goes to the furthest available waypoint.
  """
  def part2(input) do
    counts = input |> parse_input() |> Enum.frequencies()
    total = counts |> Map.values() |> Enum.sum()

    Enum.reduce(1..total, {0, 0, counts}, fn _step, {position, distance, counts} ->
      {color, step} = best_instruction(position, counts)

      {rem(position + step, 6), distance + step, Map.update!(counts, color, &(&1 - 1))}
    end)
    |> elem(1)
  end

  # The instruction that moves the robot the furthest, out of the ones left.
  defp best_instruction(position, counts) do
    0..5
    |> Enum.map(fn color -> {color, distance_to(position, color)} end)
    |> Enum.sort_by(fn {_color, step} -> step end, :desc)
    |> Enum.find(fn {color, _step} -> Map.get(counts, color, 0) > 0 end)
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
