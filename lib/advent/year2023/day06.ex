defmodule Advent.Year2023.Day06 do
  @doc """
  Product of the number of ways to beat each race's record.
  """
  def part1(input) do
    {times, distances} = parse_input(input)

    times
    |> Enum.zip(distances)
    |> Enum.map(fn {time, distance} ->
      ways({String.to_integer(time), String.to_integer(distance)})
    end)
    |> Enum.product()
  end

  @doc """
  Same, with all the times and distances joined into one big race.
  """
  def part2(input) do
    {times, distances} = parse_input(input)

    time = times |> Enum.join() |> String.to_integer()
    distance = distances |> Enum.join() |> String.to_integer()

    ways({time, distance})
  end

  # The distance grows with the time held, peaks at half the race, and shrinks
  # again, so the winning holds are the two ends of a range.
  defp ways({time, distance}) do
    peak = div(time, 2)

    if peak * (time - peak) <= distance do
      0
    else
      last_winning(peak, time - 1, time, distance) - first_winning(1, peak, time, distance) + 1
    end
  end

  defp first_winning(low, low, time, distance) do
    if low * (time - low) > distance, do: low
  end

  defp first_winning(low, high, time, distance) do
    middle = div(low + high, 2)

    if middle * (time - middle) > distance,
      do: first_winning(low, middle, time, distance),
      else: first_winning(middle + 1, high, time, distance)
  end

  defp last_winning(high, high, time, distance) do
    if high * (time - high) > distance, do: high
  end

  defp last_winning(low, high, time, distance) do
    middle = div(low + high + 1, 2)

    if middle * (time - middle) > distance,
      do: last_winning(middle, high, time, distance),
      else: last_winning(low, middle - 1, time, distance)
  end

  @doc false
  def parse_input(input) do
    [times, distances] =
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        line |> String.replace(~r/\D+/, " ") |> String.split(" ", trim: true)
      end)

    {times, distances}
  end
end
