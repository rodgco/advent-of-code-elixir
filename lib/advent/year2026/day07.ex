defmodule Advent.Year2026.Day07 do
  @doc """
  Returns the coordinates of the `SHOVEL` as an `"x,y"` string.
  """
  def part1(input) do
    input
    |> parse_input()
    |> resolve()
    |> Map.fetch!("SHOVEL")
    |> then(fn {x, y} -> "#{x},#{y}" end)
  end

  def part2(input) do
    input
  end

  # Applies whatever rules can be applied until nothing new is learned.
  defp resolve(rules) do
    settle(rules, Enum.reduce(rules, %{}, &apply_rule/2))
  end

  defp settle(rules, known) do
    next = Enum.reduce(rules, known, &apply_rule/2)

    if map_size(next) == map_size(known), do: next, else: settle(rules, next)
  end

  defp apply_rule({:at, name, position}, known), do: Map.put_new(known, name, position)

  defp apply_rule({:offset, name, {dx, dy}, from}, known) do
    known
    |> put_derived(name, from, fn {x, y} -> {x + dx, y + dy} end)
    |> put_derived(from, name, fn {x, y} -> {x - dx, y - dy} end)
  end

  defp apply_rule({:between, name, first, second}, known) do
    known
    |> put_between(name, first, second)
    |> put_midpoint(first, name, second)
    |> put_midpoint(second, name, first)
  end

  defp put_derived(known, name, from, fun) do
    case {Map.fetch(known, name), Map.fetch(known, from)} do
      {{:ok, _position}, _} -> known
      {:error, {:ok, position}} -> Map.put(known, name, fun.(position))
      _ -> known
    end
  end

  # `middle` is halfway between `name` and `other`, so knowing any two of them
  # places the third.
  defp put_between(known, middle, name, other) do
    with {:ok, first} <- Map.fetch(known, name),
         {:ok, second} <- Map.fetch(known, other) do
      Map.put_new(known, middle, midpoint(first, second))
    else
      _ -> known
    end
  end

  defp put_midpoint(known, name, middle, other) do
    with {:ok, middle_position} <- Map.fetch(known, middle),
         {:ok, other_position} <- Map.fetch(known, other) do
      Map.put_new(known, name, reflect(middle_position, other_position))
    else
      _ -> known
    end
  end

  defp midpoint({a_x, a_y}, {b_x, b_y}), do: {div(a_x + b_x, 2), div(a_y + b_y, 2)}

  defp reflect({middle_x, middle_y}, {other_x, other_y}),
    do: {2 * middle_x - other_x, 2 * middle_y - other_y}

  defp parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_rule(String.trim(&1)))
  end

  defp parse_rule(rule) do
    cond do
      match = Regex.run(~r/^(\w+) is at (-?\d+),(-?\d+)$/, rule) ->
        [_, name, x, y] = match
        {:at, name, {String.to_integer(x), String.to_integer(y)}}

      match = Regex.run(~r/^(\w+) is ([+-]\d+),([+-]\d+) from (\w+)$/, rule) ->
        [_, name, dx, dy, from] = match
        {:offset, name, {String.to_integer(dx), String.to_integer(dy)}, from}

      match = Regex.run(~r/^(\w+) is between (\w+) and (\w+)$/, rule) ->
        [_, name, first, second] = match
        {:between, name, first, second}
    end
  end
end
