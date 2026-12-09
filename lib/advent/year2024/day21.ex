defmodule Advent.Year2024.Day21 do
  @numeric %{
    keys: %{
      "7" => {0, 0},
      "8" => {1, 0},
      "9" => {2, 0},
      "4" => {0, 1},
      "5" => {1, 1},
      "6" => {2, 1},
      "1" => {0, 2},
      "2" => {1, 2},
      "3" => {2, 2},
      "0" => {1, 3},
      "A" => {2, 3}
    },
    gap: {0, 3}
  }

  @directional %{
    keys: %{"^" => {1, 0}, "A" => {2, 0}, "<" => {0, 1}, "v" => {1, 1}, ">" => {2, 1}},
    gap: {0, 0}
  }

  @doc """
  Complexity of every code with two directional keypads in between.
  """
  def part1(input) do
    input
    |> parse_input()
    |> Enum.map(fn {code, value} -> value * complexity(code, 3) end)
    |> Enum.sum()
  end

  @doc """
  Same, with 25 directional keypads in between.
  """
  def part2(input) do
    input
    |> parse_input()
    |> Enum.map(fn {code, value} -> value * complexity(code, 26) end)
    |> Enum.sum()
  end

  defp complexity(code, pads) do
    :ets.new(:keypad, [:named_table, :public, :set])

    code
    |> cost(@numeric, pads)
    |> tap(fn _ -> :ets.delete(:keypad) end)
  end

  # `pads` counts this keypad and every keypad above it: with zero pads left the
  # human presses the keys directly.
  defp cost(code, _pad, 0), do: byte_size(code)

  defp cost(code, pad, pads) do
    case :ets.lookup(:keypad, {code, pads}) do
      [{_key, total}] ->
        total

      [] ->
        total = code |> transitions() |> Enum.map(&cheapest(&1, pad, pads)) |> Enum.sum()
        :ets.insert(:keypad, {{code, pads}, total})
        total
    end
  end

  defp cheapest({from, to}, pad, pads) do
    pad
    |> paths(from, to)
    |> Enum.map(fn path -> cost(path <> "A", @directional, pads - 1) end)
    |> Enum.min()
  end

  # Pairs of keys the arm has to travel between, starting from the `A` key.
  defp transitions(code) do
    code
    |> String.codepoints()
    |> Enum.reduce({"A", []}, fn key, {previous, transitions} ->
      {key, [{previous, key} | transitions]}
    end)
    |> elem(1)
    |> Enum.reverse()
  end

  # Every shortest way to move between two keys without crossing the gap.
  defp paths(pad, from, to) do
    {fx, fy} = Map.fetch!(pad.keys, from)
    {tx, ty} = Map.fetch!(pad.keys, to)

    horizontal = String.duplicate(if(tx >= fx, do: ">", else: "<"), abs(tx - fx))
    vertical = String.duplicate(if(ty >= fy, do: "v", else: "^"), abs(ty - fy))

    [horizontal <> vertical, vertical <> horizontal]
    |> Enum.uniq()
    |> Enum.filter(&allowed?(pad, {fx, fy}, &1))
  end

  defp allowed?(_pad, _position, ""), do: true

  defp allowed?(pad, {x, y}, path) do
    [step | rest] = String.codepoints(path)

    next =
      case step do
        "^" -> {x, y - 1}
        "v" -> {x, y + 1}
        "<" -> {x - 1, y}
        ">" -> {x + 1, y}
      end

    next != pad.gap and allowed?(pad, next, Enum.join(rest))
  end

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn code ->
      value = code |> String.replace(~r/\D/, "") |> String.to_integer()
      {code, value}
    end)
  end
end
