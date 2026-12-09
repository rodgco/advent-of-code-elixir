defmodule Advent.Year2023.Day01 do
  @digits %{
    "one" => 1,
    "two" => 2,
    "three" => 3,
    "four" => 4,
    "five" => 5,
    "six" => 6,
    "seven" => 7,
    "eight" => 8,
    "nine" => 9
  }

  @doc """
  Sum of the first and last digit of every line.
  """
  def part1(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&calibration(&1, ~r/\d/))
    |> Enum.sum()
  end

  @doc """
  Same, but spelled out numbers count as digits too.
  """
  def part2(input) do
    pattern = ~r/(\d|one|two|three|four|five|six|seven|eight|nine)/

    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line -> calibration(line, pattern) end)
    |> Enum.sum()
  end

  defp calibration(line, pattern) do
    first = pattern |> Regex.run(line) |> hd() |> digit()
    last = line |> last_match(pattern) |> digit()

    first * 10 + last
  end

  # The last match has to be searched from the right, since `.*` is greedy.
  defp last_match(line, pattern) do
    line
    |> String.codepoints()
    |> Enum.with_index()
    |> Enum.reverse()
    |> Enum.find_value(fn {_char, index} ->
      case Regex.run(pattern, String.slice(line, index..-1//1)) do
        [match | _rest] -> if byte_size(match) > 0, do: match
        _ -> nil
      end
    end)
  end

  defp digit(value) when byte_size(value) == 1, do: String.to_integer(value)
  defp digit(value), do: Map.fetch!(@digits, value)
end
