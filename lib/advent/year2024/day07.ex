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

  def part2(input) do
    input
  end

  defp parse_input(input) do
    input
    |> Input.to_list(fn line ->
      line
      |> String.split(~r/\s|:/, trim: true)
      |> Enum.map(&String.to_integer(&1))
    end)
  end
end
