defmodule Advent.Year2023.Day03 do
  alias AocKit.Parse

  @doc """
  Sum of the part numbers: numbers touching a symbol.
  """
  def part1(input) do
    rows = parse_input(input)

    rows
    |> numbers()
    |> Enum.filter(fn number -> Enum.any?(borders(number), &symbol?(rows, &1)) end)
    |> Enum.map(fn number -> number.value end)
    |> Enum.sum()
  end

  @doc """
  Sum of the gear ratios: numbers around a `*` that touches exactly two.
  """
  def part2(input) do
    rows = parse_input(input)
    parts = numbers(rows)

    rows
    |> gears()
    |> Enum.map(fn gear -> adjacent(parts, gear) end)
    |> Enum.filter(fn touching -> length(touching) == 2 end)
    |> Enum.map(fn [left, right] -> left.value * right.value end)
    |> Enum.sum()
  end

  defp gears(rows) do
    rows
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      ~r/\*/
      |> Regex.scan(row, return: :index)
      |> Enum.map(fn [{start, _length}] -> {start, y} end)
    end)
  end

  defp adjacent(parts, {x, y}) do
    Enum.filter(parts, fn number ->
      number.row in (y - 1)..(y + 1)//1 and
        number.start <= x + 1 and number.start + number.length - 1 >= x - 1
    end)
  end

  defp numbers(rows) do
    rows
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      ~r/\d+/
      |> Regex.scan(row, return: :index)
      |> Enum.map(fn [{start, length}] ->
        %{
          row: y,
          start: start,
          length: length,
          value: String.to_integer(binary_part(row, start, length))
        }
      end)
    end)
  end

  # All cells around the number (one row above and below included).
  defp borders(number) do
    for y <- (number.row - 1)..(number.row + 1)//1,
        x <- (number.start - 1)..(number.start + number.length)//1,
        do: {x, y}
  end

  defp symbol?(rows, {x, y}) do
    case cell(rows, x, y) do
      nil -> false
      "." -> false
      symbol -> not Regex.match?(~r/\d/, symbol)
    end
  end

  defp cell(rows, x, y) do
    cond do
      x < 0 or y < 0 or y >= length(rows) -> nil
      x >= byte_size(Enum.at(rows, y)) -> nil
      true -> binary_part(Enum.at(rows, y), x, 1)
    end
  end

  @doc false
  def parse_input(input), do: Parse.lines(input)
end
