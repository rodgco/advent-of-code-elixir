defmodule Advent.Year2023.Day19 do
  @doc """
  Sum of the ratings of every accepted part.
  """
  def part1(input) do
    {workflows, parts} = parse_input(input)

    parts
    |> Enum.filter(fn part -> run(workflows, "in", part) == :accepted end)
    |> Enum.map(fn part -> part[:x] + part[:m] + part[:a] + part[:s] end)
    |> Enum.sum()
  end

  defp run(_workflows, "A", _part), do: :accepted
  defp run(_workflows, "R", _part), do: :rejected

  defp run(workflows, name, part) do
    workflows
    |> Map.fetch!(name)
    |> Enum.find(fn
      :accept -> false
      :reject -> false
      rule -> matches?(rule, part)
    end)
    |> case do
      nil -> run(workflows, Map.fetch!(workflows, name) |> List.last() |> target(), part)
      :accept -> :accepted
      :reject -> :rejected
      rule -> run(workflows, target(rule), part)
    end
  end

  defp matches?({:always, _destination}, _part), do: true
  defp matches?({field, "<", value, _target}, part), do: part[field] < value
  defp matches?({field, ">", value, _target}, part), do: part[field] > value

  defp target(:accept), do: "A"
  defp target(:reject), do: "R"
  defp target({:always, destination}), do: destination
  defp target({_field, _op, _value, destination}), do: destination

  @doc false
  def parse_input(input) do
    [workflow_block, parts_block] = String.split(input, "\n\n", parts: 2)

    workflows =
      workflow_block
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [name, rules] = Regex.run(~r/^(\w+)\{(.*)\}$/, line) |> tl()
        {name, parse_rules(String.split(rules, ","))}
      end)

    parts =
      parts_block
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        Regex.scan(~r/([xmas])=(\d+)/, line)
        |> Map.new(fn [_, field, value] -> {String.to_atom(field), String.to_integer(value)} end)
      end)

    {workflows, parts}
  end

  defp parse_rules(rules) do
    Enum.map(rules, fn rule ->
      case Regex.run(~r/^([xmas])([<>])(\d+):(\w+)$/, rule) do
        [_, field, op, value, destination] ->
          {String.to_atom(field), op, String.to_integer(value), destination}

        nil ->
          case rule do
            "A" -> :accept
            "R" -> :reject
            destination -> {:always, destination}
          end
      end
    end)
  end

  @doc """
  Number of distinct rating combinations that are accepted.
  """
  def part2(input) do
    {workflows, _parts} = parse_input(input)

    ranges = Map.new([:x, :m, :a, :s], fn field -> {field, {1, 4000}} end)

    count(workflows, "in", ranges)
  end

  defp count(_workflows, "A", ranges) do
    Enum.map([:x, :m, :a, :s], fn field -> ranges |> Map.fetch!(field) |> width() end)
    |> Enum.product()
  end

  defp count(_workflows, "R", _ranges), do: 0

  defp count(workflows, name, ranges),
    do: count_rules(Map.fetch!(workflows, name), ranges, workflows)

  defp count_rules([rule], ranges, workflows), do: count(workflows, target(rule), ranges)

  defp count_rules([{field, operator, value, destination} | rest], ranges, workflows) do
    {low, high} = Map.fetch!(ranges, field)

    {inside, outside} =
      case operator do
        "<" ->
          {%{ranges | field => {low, min(high, value - 1)}},
           %{ranges | field => {max(low, value), high}}}

        ">" ->
          {%{ranges | field => {max(low, value + 1), high}},
           %{ranges | field => {low, min(high, value)}}}
      end

    accepted = if nonempty?(inside, field), do: count(workflows, destination, inside), else: 0
    rest_count = if nonempty?(outside, field), do: count_rules(rest, outside, workflows), else: 0

    accepted + rest_count
  end

  defp width({low, high}), do: max(0, high - low + 1)

  defp nonempty?(ranges, field) do
    {low, high} = Map.fetch!(ranges, field)
    low <= high
  end
end
