defmodule Advent.Year2024.Day03 do
  @mul ~r/mul\((\d+),(\d+)\)/

  @doc """
  Sum of every multiplication in the input.
  """
  def part1(input) do
    input
    |> instructions(@mul)
    |> compute()
  end

  @doc """
  Same, but `don't()` disables multiplications until the next `do()`.
  """
  def part2(input) do
    input
    |> instructions(Regex.compile!("mul\\((\\d+),(\\d+)\\)|do\\(\\)|don't\\(\\)"))
    |> compute()
  end

  defp instructions(input, pattern) do
    pattern |> Regex.scan(input) |> Enum.map(&hd/1)
  end

  defp compute(instructions) do
    {_enabled, total} =
      Enum.reduce(instructions, {true, 0}, fn
        "do()", {_enabled, total} -> {true, total}
        "don't()", {_enabled, total} -> {false, total}
        _instruction, {false, total} -> {false, total}
        instruction, {true, total} -> {true, total + product(instruction)}
      end)

    total
  end

  defp product(instruction) do
    [_, left, right] = Regex.run(@mul, instruction)
    String.to_integer(left) * String.to_integer(right)
  end
end
