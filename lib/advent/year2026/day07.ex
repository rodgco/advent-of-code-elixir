defmodule Advent.Year2026.Day07 do
  alias AocKit.Parse

  @doc """
  Returns the coordinates of the `SHOVEL` as an `"x,y"` string.
  """
  def part1(input) do
    input
    |> locate("SHOVEL")
  end

  @doc """
  Returns the coordinates of the location named `X` as an `"x,y"` string.

  The whole manual is solved as a linear system: the single step propagation
  above gets stuck on loops of `between` instructions, which elimination
  untangles.
  """
  def part2(input) do
    rules = parse_input(input)

    x = rules |> solve(:x) |> Map.fetch!("X")
    y = rules |> solve(:y) |> Map.fetch!("X")

    "#{round(x)},#{round(y)}"
  end

  @doc false
  # Solves every equation of one axis and returns the coordinates found.
  def solve(rules, axis) do
    rules
    |> Enum.map(&equation(&1, axis))
    |> eliminate([])
    |> evaluate(%{})
  end

  defp equation({:at, name, position}, axis), do: {%{name => 1}, element(position, axis)}

  defp equation({:offset, name, delta, from}, axis) do
    {%{name => 1, from => -1}, element(delta, axis)}
  end

  defp equation({:between, name, first, second}, _axis) do
    {%{name => 2, first => -1, second => -1}, 0}
  end

  defp element({x, _y}, :x), do: x
  defp element({_x, y}, :y), do: y

  # Gaussian elimination, keeping each removed variable as a definition in
  # terms of the ones that are still unknown.
  defp eliminate([], definitions), do: definitions

  defp eliminate(equations, definitions) do
    equations = Enum.reject(equations, fn {coefficients, _constant} -> coefficients == %{} end)

    case Enum.find_index(equations, fn {coefficients, _constant} ->
           map_size(coefficients) == 1
         end) do
      nil ->
        case equations do
          [] ->
            definitions

          [{coefficients, constant} | rest] ->
            [{variable, coefficient} | others] = Map.to_list(coefficients)

            expression =
              {Map.new(others, fn {other, value} -> {other, -value / coefficient} end),
               constant / coefficient}

            definitions =
              Enum.map(definitions, &substitute_definition(&1, variable, expression))

            eliminate(Enum.map(rest, &substitute(&1, variable, expression)), [
              {variable, expression} | definitions
            ])
        end

      index ->
        {coefficients, constant} = Enum.at(equations, index)
        [{variable, coefficient}] = Map.to_list(coefficients)
        expression = {%{}, constant / coefficient}

        definitions =
          Enum.map(definitions, &substitute_definition(&1, variable, expression))

        rest =
          equations
          |> List.delete_at(index)
          |> Enum.map(&substitute(&1, variable, expression))

        eliminate(rest, [{variable, expression} | definitions])
    end
  end

  defp substitute({coefficients, constant}, variable, {expression, offset}) do
    case Map.pop(coefficients, variable) do
      {nil, _coefficients} ->
        {coefficients, constant}

      {value, coefficients} ->
        coefficients =
          Enum.reduce(expression, coefficients, fn {other, coefficient}, coefficients ->
            Map.update(coefficients, other, value * coefficient, &(&1 + value * coefficient))
          end)
          |> Enum.reject(fn {_other, coefficient} -> coefficient == 0 end)
          |> Map.new()

        {coefficients, constant - value * offset}
    end
  end

  # Definitions keep their constant on the same side as the variable, unlike
  # equations, so the constant moves the other way.
  defp substitute_definition({variable, {coefficients, constant}}, solved, {expression, offset}) do
    case Map.pop(coefficients, solved) do
      {nil, _coefficients} ->
        {variable, {coefficients, constant}}

      {value, coefficients} ->
        coefficients =
          Enum.reduce(expression, coefficients, fn {other, coefficient}, coefficients ->
            Map.update(coefficients, other, value * coefficient, &(&1 + value * coefficient))
          end)
          |> Enum.reject(fn {_other, coefficient} -> coefficient == 0 end)
          |> Map.new()

        {variable, {coefficients, constant + value * offset}}
    end
  end

  defp evaluate([], values), do: values

  defp evaluate([{variable, {coefficients, constant}} | definitions], values) do
    total =
      Enum.reduce(coefficients, constant, fn {other, coefficient}, total ->
        total + coefficient * Map.get(values, other, 0.0)
      end)

    evaluate(definitions, Map.put(values, variable, total))
  end

  defp locate(input, name) do
    input
    |> parse_input()
    |> resolve()
    |> Map.fetch!(name)
    |> then(fn {x, y} -> "#{x},#{y}" end)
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

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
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
