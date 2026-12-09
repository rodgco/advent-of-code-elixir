defmodule Advent.Year2024.Day24 do
  @doc """
  The number on the wires starting with `z` once the circuit settles.
  """
  def part1(input) do
    {wires, gates} = parse_input(input)

    wires
    |> settle(gates)
    |> z_value()
  end

  def part2(input) do
    input
  end

  @doc false
  def settle(wires, gates) do
    ready =
      Enum.filter(gates, fn {left, _op, right, _out} ->
        Map.has_key?(wires, left) and Map.has_key?(wires, right)
      end)

    if ready == [] do
      wires
    else
      {wires, gates} =
        Enum.reduce(ready, {wires, gates}, fn gate = {left, op, right, out}, {wires, gates} ->
          value = apply_gate(op, Map.fetch!(wires, left), Map.fetch!(wires, right))
          {Map.put(wires, out, value), List.delete(gates, gate)}
        end)

      settle(wires, gates)
    end
  end

  defp apply_gate("AND", left, right), do: Bitwise.band(left, right)
  defp apply_gate("OR", left, right), do: Bitwise.bor(left, right)
  defp apply_gate("XOR", left, right), do: Bitwise.bxor(left, right)

  defp z_value(wires) do
    wires
    |> Enum.filter(fn {name, _value} -> String.starts_with?(name, "z") end)
    |> Enum.map(fn {name, value} ->
      {String.to_integer(String.replace_prefix(name, "z", "")), value}
    end)
    |> Enum.reduce(0, fn {bit, value}, total -> total + Bitwise.bsl(value, bit) end)
  end

  @doc false
  def parse_input(input) do
    [wire_block, gate_block] = String.split(input, "\n\n", parts: 2)

    wires =
      wire_block
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [name, value] = String.split(line, ": ")
        {name, String.to_integer(value)}
      end)

    gates =
      gate_block
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [left, op, right, out] = Regex.run(~r/(\w+) (AND|OR|XOR) (\w+) -> (\w+)/, line) |> tl()
        {left, op, right, out}
      end)

    {wires, gates}
  end
end
