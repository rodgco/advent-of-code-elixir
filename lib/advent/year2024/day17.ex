defmodule Advent.Year2024.Day17 do
  @doc """
  The output of running the program, comma separated.
  """
  def part1(input) do
    machine = parse_input(input)

    machine
    |> run()
    |> Enum.join(",")
  end

  @doc """
  The lowest initial A that makes the program output a copy of itself.

  Each output comes from three more bits of A, so A is built up one octal digit
  at a time, checking the outputs already fixed.
  """
  def part2(input) do
    %{program: program} = machine = parse_input(input)

    Enum.reduce(1..length(program), [0], fn matched, candidates ->
      for candidate <- candidates,
          digit <- 0..7,
          attempt = candidate * 8 + digit,
          attempt |> run_with(machine) |> Enum.take(-matched) == Enum.take(program, -matched),
          do: attempt
    end)
    |> Enum.min()
  end

  defp run_with(a, %{program: program}) do
    run(%{registers: %{a: a, b: 0, c: 0}, program: program})
  end

  @doc false
  def run(machine) do
    execute(machine, 0, [])
  end

  defp execute(%{registers: registers, program: program}, pointer, output) do
    with true <- pointer + 1 < length(program),
         opcode = Enum.at(program, pointer),
         operand = Enum.at(program, pointer + 1) do
      {registers, pointer, output} = step(opcode, operand, registers, pointer, output)
      execute(%{registers: registers, program: program}, pointer, output)
    else
      _ -> Enum.reverse(output)
    end
  end

  defp step(0, operand, registers, pointer, output),
    do: {%{registers | a: shift(registers.a, combo(operand, registers))}, pointer + 2, output}

  defp step(1, operand, registers, pointer, output),
    do: {%{registers | b: Bitwise.bxor(registers.b, operand)}, pointer + 2, output}

  defp step(2, operand, registers, pointer, output),
    do: {%{registers | b: Integer.mod(combo(operand, registers), 8)}, pointer + 2, output}

  defp step(3, operand, registers, pointer, output) do
    if registers.a == 0,
      do: {registers, pointer + 2, output},
      else: {registers, operand, output}
  end

  defp step(4, _operand, registers, pointer, output),
    do: {%{registers | b: Bitwise.bxor(registers.b, registers.c)}, pointer + 2, output}

  defp step(5, operand, registers, pointer, output),
    do: {registers, pointer + 2, [Integer.mod(combo(operand, registers), 8) | output]}

  defp step(6, operand, registers, pointer, output),
    do: {%{registers | b: shift(registers.a, combo(operand, registers))}, pointer + 2, output}

  defp step(7, operand, registers, pointer, output),
    do: {%{registers | c: shift(registers.a, combo(operand, registers))}, pointer + 2, output}

  defp shift(value, amount), do: Bitwise.bsr(value, amount)

  defp combo(operand, registers) do
    case operand do
      4 -> registers.a
      5 -> registers.b
      6 -> registers.c
      value -> value
    end
  end

  @doc false
  def parse_input(input) do
    [a, b, c] =
      Regex.scan(~r/Register [ABC]: (\d+)/, input)
      |> Enum.map(fn [_, n] -> String.to_integer(n) end)

    [program] =
      Regex.scan(~r/Program: ([\d,]+)/, input)
      |> Enum.map(fn [_, p] -> p |> String.split(",") |> Enum.map(&String.to_integer/1) end)

    %{registers: %{a: a, b: b, c: c}, program: program}
  end
end
