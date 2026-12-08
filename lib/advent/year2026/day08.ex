defmodule Advent.Year2026.Day08 do
  @doc """
  Returns the password generated from the seed.
  """
  def part1(input) do
    %{seed: seed, start: start, length: length} = parse_input(input)

    seed
    |> extend(start + length - 1)
    |> String.slice(start - 1, length)
  end

  def part2(input) do
    input
  end

  # Each step appends the `step` letters starting at the `step`th letter, in
  # reverse, until the string is long enough.
  defp extend(string, needed, step \\ 1) do
    if String.length(string) >= needed do
      string
    else
      chunk = string |> String.slice(step - 1, step) |> String.reverse()

      extend(string <> chunk, needed, step + 1)
    end
  end

  defp parse_input(input) do
    fields =
      input
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [key, value] = String.split(line, ": ", parts: 2)
        {key, String.trim(value)}
      end)

    %{
      seed: Map.fetch!(fields, "Seed"),
      start: fields |> Map.fetch!("Password start") |> String.to_integer(),
      length: fields |> Map.fetch!("Password length") |> String.to_integer()
    }
  end
end
