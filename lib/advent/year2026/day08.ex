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

  @doc """
  Returns the password with 100000000000000 added to its starting position.

  The extended string is far too long to build, so each letter is traced back
  through the steps that produced it.
  """
  def part2(input) do
    %{seed: seed, start: start, length: length} = parse_input(input)

    first = start + 100_000_000_000_000

    for position <- first..(first + length - 1), into: "" do
      letter_at(seed, position)
    end
  end

  # Length of the string after `step` steps.
  defp length_after(seed, step), do: byte_size(seed) + div(step * (step + 1), 2)

  # The letter at `position` (one based) is `2 * step - index` letters into the
  # string from before `step`, where `index` counts into the reversed block.
  defp letter_at(seed, position) when position <= byte_size(seed) do
    binary_part(seed, position - 1, 1)
  end

  defp letter_at(seed, position) do
    step = first_step(position, byte_size(seed))
    before = length_after(seed, step - 1)

    letter_at(seed, 2 * step - (position - before))
  end

  # Smallest step whose string is long enough to hold `position`: the first
  # `step` where `seed_length + step * (step + 1) / 2` reaches it.
  defp first_step(position, seed_length) do
    twice = 2 * (position - seed_length)
    guess = max(1, trunc(:math.sqrt(twice)) - 1)

    step_at_least(guess, twice)
  end

  defp step_at_least(step, twice) do
    if step * (step + 1) < twice, do: step_at_least(step + 1, twice), else: step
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
