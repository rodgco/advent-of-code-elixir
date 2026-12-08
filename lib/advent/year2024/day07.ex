defmodule Advent.Year2024.Day07 do
  def part1(input) do
    operators = [&+/2, &*/2]

    input
    |> parse_input()
    |> Enum.reduce(0, fn equation, acc ->
      [expected | numbers] = equation

      [first | rest] = numbers

      calibrated =
        0..(2 ** length(rest))
        |> Enum.reduce_while(false, fn number, acc ->
          operations = Numbers.to_bit_list(number, length(rest))

          result =
            rest
            |> Enum.with_index()
            |> Enum.reduce(first, fn value, acc ->
              {number, index} = value

              operation = Enum.at(operators, Enum.at(operations, index))

              operation.(acc, number)
            end)

          if result === expected do
            {:halt, true}
          else
            {:cont, acc}
          end
        end)

      if calibrated do
        acc + expected
      else
        acc
      end
    end)
  end

  @doc """
  Same calibration, but with concatenation as a third operator.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.reduce(0, fn [expected | numbers], acc ->
      if calibratable?(numbers, expected), do: acc + expected, else: acc
    end)
  end

  # Operators only ever grow the running total, so anything above the expected
  # value can be pruned.
  defp calibratable?([first | rest], expected), do: reachable?(rest, first, expected)
  defp calibratable?([], expected), do: expected == 0

  defp reachable?([], total, expected), do: total == expected

  defp reachable?([number | rest], total, expected) when total <= expected do
    reachable?(rest, total + number, expected) or
      reachable?(rest, total * number, expected) or
      reachable?(rest, concatenate(total, number), expected)
  end

  defp reachable?(_numbers, _total, _expected), do: false

  defp concatenate(left, right), do: left * magnitude(right) + right

  defp magnitude(0), do: 10
  defp magnitude(number), do: magnitude(number, 1)

  defp magnitude(0, scale), do: scale
  defp magnitude(number, scale), do: magnitude(div(number, 10), scale * 10)

  defp parse_input(input) do
    input
    |> Input.to_list(fn line ->
      line
      |> String.split(~r/\s|:/, trim: true)
      |> Enum.map(&String.to_integer(&1))
    end)
  end
end
