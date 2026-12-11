defmodule Advent.Year2026.Day11 do
  alias AocKit.Parse

  @add ~r/^acc = acc \+ (-?\d+)(?: if acc ([<>]) (-?\d+))?$/
  @subtract ~r/^acc = (-?\d+) - acc(?: if acc ([<>]) (-?\d+))?$/

  @doc """
  Returns the location ID the logistics software reports for item 2026.
  """
  def part1(input) do
    input
    |> parse()
    |> run(2026)
  end

  @doc """
  Returns how many location IDs produce item number 2026.

  Working backwards, every instruction maps a set of accumulator values that
  still reach 2026 to the set that reaches it just before the instruction. Both
  kinds of instruction are affine, so intervals stay intervals, and the
  condition only trims the set.
  """
  def part2(input) do
    input
    |> parse()
    |> Enum.reverse()
    |> Enum.reduce([{2026, 2026}], fn instruction, values ->
      preimage(instruction, values)
    end)
    |> Enum.map(fn {low, high} -> high - low + 1 end)
    |> Enum.sum()
  end

  defp parse(input) do
    input
    |> Parse.lines(trim: true)
    |> Enum.map(&instruction/1)
  end

  defp instruction(line) do
    case Regex.run(@add, line) do
      [_, x | condition] ->
        {:add, String.to_integer(x), condition(condition)}

      nil ->
        [_, x | condition] = Regex.run(@subtract, line)
        {:subtract, String.to_integer(x), condition(condition)}
    end
  end

  defp condition([]), do: :always
  defp condition([operator, y]), do: {operator, String.to_integer(y)}

  defp run(instructions, item) do
    Enum.reduce(instructions, item, &execute/2)
  end

  defp execute({operation, x, condition}, acc) do
    if applies?(condition, acc) do
      case operation do
        :add -> acc + x
        :subtract -> x - acc
      end
    else
      acc
    end
  end

  defp applies?(:always, _acc), do: true
  defp applies?({"<", y}, acc), do: acc < y
  defp applies?({">", y}, acc), do: acc > y

  # The accumulator values before an instruction that reach one of the values
  # after it. Every interval is inclusive. A skipped instruction leaves the
  # accumulator alone, so values that already reach it are kept as well.
  defp preimage({:add, x, condition}, values) do
    ran =
      values
      |> Enum.map(fn {low, high} -> {low - x, high - x} end)
      |> restrict(condition)

    merge(ran ++ restrict(values, complement(condition)))
  end

  defp preimage({:subtract, x, condition}, values) do
    ran =
      values
      |> Enum.map(fn {low, high} -> {x - high, x - low} end)
      |> restrict(condition)

    merge(ran ++ restrict(values, complement(condition)))
  end

  defp complement(:always), do: :never
  defp complement({"<", y}), do: {">=", y}
  defp complement({">", y}), do: {"<=", y}

  defp restrict(_values, :never), do: []
  defp restrict(values, :always), do: values

  defp restrict(values, {"<", y}) do
    values
    |> Enum.map(fn {low, high} -> {low, min(high, y - 1)} end)
    |> Enum.reject(fn {low, high} -> low > high end)
  end

  defp restrict(values, {">", y}) do
    values
    |> Enum.map(fn {low, high} -> {max(low, y + 1), high} end)
    |> Enum.reject(fn {low, high} -> low > high end)
  end

  defp restrict(values, {"<=", y}) do
    values
    |> Enum.map(fn {low, high} -> {low, min(high, y)} end)
    |> Enum.reject(fn {low, high} -> low > high end)
  end

  defp restrict(values, {">=", y}) do
    values
    |> Enum.map(fn {low, high} -> {max(low, y), high} end)
    |> Enum.reject(fn {low, high} -> low > high end)
  end

  defp merge(values) do
    values
    |> Enum.sort()
    |> Enum.reduce([], fn {low, high}, merged ->
      case merged do
        [{previous_low, previous_high} | rest] when low <= previous_high + 1 ->
          [{previous_low, max(previous_high, high)} | rest]

        _ ->
          [{low, high} | merged]
      end
    end)
    |> Enum.reverse()
  end
end
