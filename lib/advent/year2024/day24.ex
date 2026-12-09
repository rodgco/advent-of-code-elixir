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

  @doc """
  The eight wires that need swapping, sorted and comma separated.

  The gates should form a ripple-carry adder, so each bit's wires are walked in
  order; the first wire that breaks the pattern is swapped with the wire the
  pattern expects there.
  """
  def part2(input) do
    {wires, gates} = parse_input(input)
    bits = highest(wires)

    gates
    |> repair(bits, [])
    |> Enum.flat_map(fn {a, b} -> [a, b] end)
    |> Enum.sort()
    |> Enum.join(",")
  end

  defp highest(wires) do
    wires
    |> Map.keys()
    |> Enum.filter(&String.starts_with?(&1, "x"))
    |> Enum.map(&(String.replace_prefix(&1, "x", "") |> String.to_integer()))
    |> Enum.max()
  end

  defp repair(gates, bits, swaps) when length(swaps) < 8 do
    case analyse(gates, bits) do
      :ok ->
        []

      {:fix, _bit, {a, b}} ->
        [{a, b} | repair(swap(gates, a, b), bits, [{a, b} | swaps])]

      {:stuck, bit} ->
        {a, b} =
          gates
          |> candidates(bits, bit)
          |> pairs()
          |> Enum.max_by(fn {a, b} -> reached(swap(gates, a, b), bits) end)

        [{a, b} | repair(swap(gates, a, b), bits, [{a, b} | swaps])]
    end
  end

  defp repair(_gates, _bits, _swaps), do: []

  defp reached(gates, bits) do
    case analyse(gates, bits) do
      :ok -> bits + 1
      {:fix, bit, _pair} -> bit
      {:stuck, bit} -> bit
    end
  end

  defp swap(gates, a, b) do
    Enum.map(gates, fn
      {left, op, right, out} when out == a -> {left, op, right, b}
      {left, op, right, out} when out == b -> {left, op, right, a}
      gate -> gate
    end)
  end

  # Walks the adder bit by bit: XOR of the inputs, XOR with the carry, AND with
  # the carry, and the carry out.
  defp analyse(gates, bits) do
    xor_wires =
      Map.new(0..bits, fn i -> {i, output(gates, ["x" <> pad(i), "y" <> pad(i)], "XOR")} end)

    and_wires =
      Map.new(0..bits, fn i -> {i, output(gates, ["x" <> pad(i), "y" <> pad(i)], "AND")} end)

    if xor_wires[0] != "z00" do
      {:fix, 0, {xor_wires[0], "z00"}}
    else
      walk_bits(gates, xor_wires, and_wires, 1, and_wires[0], bits)
    end
  end

  defp walk_bits(_gates, _xor_wires, _and_wires, bit, _carry, bits) when bit > bits, do: :ok

  defp walk_bits(gates, xor_wires, and_wires, bit, carry, bits) do
    sum = xor_wires[bit]
    expected = "z" <> pad(bit)
    z_gate = gate(gates, [sum, carry], "XOR")
    m_gate = gate(gates, [sum, carry], "AND")

    cond do
      z_gate == nil or m_gate == nil ->
        {:stuck, bit}

      elem(z_gate, 3) != expected ->
        {:fix, bit, {elem(z_gate, 3), expected}}

      gate(gates, [and_wires[bit], elem(m_gate, 3)], "OR") == nil ->
        {:stuck, bit}

      true ->
        carry = elem(gate(gates, [and_wires[bit], elem(m_gate, 3)], "OR"), 3)
        walk_bits(gates, xor_wires, and_wires, bit + 1, carry, bits)
    end
  end

  defp pad(i), do: i |> Integer.to_string() |> String.pad_leading(2, "0")

  defp gate(gates, inputs, op) do
    sorted = Enum.sort(inputs)

    Enum.find(gates, fn {left, gate_op, right, _out} ->
      gate_op == op and Enum.sort([left, right]) == sorted
    end)
  end

  defp output(gates, inputs, op) do
    case gate(gates, inputs, op) do
      nil -> nil
      gate -> elem(gate, 3)
    end
  end

  # Wires around a bit, plus a couple of gates either side of it.
  defp candidates(gates, bits, bit) do
    near =
      Enum.flat_map(max(0, bit - 1)..min(bits, bit + 1), fn i ->
        ["x" <> pad(i), "y" <> pad(i)]
      end)

    seeds =
      gates
      |> Enum.filter(fn {left, _op, right, _out} -> left in near or right in near end)
      |> Enum.flat_map(fn {left, _op, right, out} -> [left, right, out] end)
      |> MapSet.new()

    Enum.reduce(1..2, seeds, fn _, wires ->
      gates
      |> Enum.filter(fn {left, _op, right, out} ->
        MapSet.member?(wires, left) or MapSet.member?(wires, right) or MapSet.member?(wires, out)
      end)
      |> Enum.flat_map(fn {left, _op, right, out} -> [left, right, out] end)
      |> Enum.reduce(wires, &MapSet.put(&2, &1))
    end)
    |> MapSet.put("z" <> pad(bit))
    |> MapSet.to_list()
  end

  defp pairs(wires) do
    for a <- wires, b <- wires, a < b, do: {a, b}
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
