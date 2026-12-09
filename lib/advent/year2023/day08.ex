defmodule Advent.Year2023.Day08 do
  @doc """
  Steps from `AAA` to `ZZZ`.
  """
  def part1(input) do
    {instructions, nodes} = parse_input(input)

    steps(instructions, nodes, "AAA", &(&1 == "ZZZ"))
  end

  @doc """
  Steps until every path that starts with `A` ends with `Z`.
  """
  def part2(input) do
    {instructions, nodes} = parse_input(input)

    nodes
    |> Map.keys()
    |> Enum.filter(&String.ends_with?(&1, "A"))
    |> Enum.map(fn node ->
      steps(instructions, nodes, node, fn name -> String.ends_with?(name, "Z") end)
    end)
    |> Enum.reduce(&lowest_common_multiple/2)
  end

  defp lowest_common_multiple(a, b), do: div(a, Integer.gcd(a, b)) * b

  defp steps(instructions, nodes, start, finished?) do
    walk(instructions, nodes, start, 0, 0, finished?)
  end

  defp walk(instructions, nodes, node, index, count, finished?) do
    if finished?.(node), do: count, else: step(instructions, nodes, node, index, count, finished?)
  end

  defp step(instructions, nodes, node, index, count, finished?) do
    {left, right} = Map.fetch!(nodes, node)

    next =
      if Enum.at(instructions, rem(index, length(instructions))) == "R", do: right, else: left

    walk(instructions, nodes, next, index + 1, count + 1, finished?)
  end

  @doc false
  def parse_input(input) do
    [instruction_line | node_lines] = String.split(input, "\n", trim: true)

    nodes =
      node_lines
      |> Enum.map(fn line ->
        [node, left, right] = Regex.run(~r/(\w+) = \((\w+), (\w+)\)/, line) |> tl()
        {node, {left, right}}
      end)
      |> Map.new()

    {String.graphemes(instruction_line), nodes}
  end
end
