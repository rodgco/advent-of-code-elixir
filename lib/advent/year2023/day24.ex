defmodule Advent.Year2023.Day24 do
  @low 200_000_000_000_000
  @high 400_000_000_000_000

  @doc """
  Hailstone pairs that cross inside the test area, in the future.
  """
  def part1(input), do: pairs_inside(input, @low, @high)

  @doc false
  def pairs_inside(input, low, high) do
    input
    |> parse_input()
    |> pairs()
    |> Enum.count(fn {first, second} -> crosses_inside?(first, second, low, high) end)
  end

  defp crosses_inside?(
         %{position: {fx, fy, _}, velocity: {fvx, fvy, _}},
         %{position: {sx, sy, _}, velocity: {svx, svy, _}},
         low,
         high
       ) do
    denominator = fvx * svy - fvy * svx

    if denominator == 0 do
      false
    else
      {ox, oy} = {sx - fx, sy - fy}
      sign = if denominator > 0, do: 1, else: -1
      denominator = abs(denominator)

      first_time = sign * (ox * svy - oy * svx)
      second_time = sign * (ox * fvy - oy * fvx)

      first_time >= 0 and second_time >= 0 and
        inside?(fx, fy, fvx, fvy, first_time, denominator, low, high) and
        inside?(sx, sy, svx, svy, second_time, denominator, low, high)
    end
  end

  # Exact integers: the crossing is at position + numerator / denominator.
  defp inside?(px, py, vx, vy, numerator, denominator, low, high) do
    (px - low) * denominator + numerator * vx >= 0 and
      (high - px) * denominator - numerator * vx >= 0 and
      (py - low) * denominator + numerator * vy >= 0 and
      (high - py) * denominator - numerator * vy >= 0
  end

  defp pairs([]), do: []
  defp pairs([first | rest]), do: Enum.map(rest, &{first, &1}) ++ pairs(rest)

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [px, py, pz, vx, vy, vz] =
        ~r/-?\d+/
        |> Regex.scan(line)
        |> Enum.map(fn [number] -> String.to_integer(number) end)

      %{position: {px, py, pz}, velocity: {vx, vy, vz}}
    end)
  end

  @doc """
  Sum of the coordinates of a rock that hits every hailstone.

  Three hailstones give nine linear equations in the rock's position and
  velocity; the cross products eliminate the unknown meeting times.
  """
  def part2(input) do
    [base | rest] = parse_input(input)

    rows =
      rest
      |> Enum.take(3)
      |> Enum.flat_map(&equations(base, &1))

    {px, py, pz} = solve(rows)
    px + py + pz
  end

  defp equations(first, second) do
    d =
      {elem(first.velocity, 0) - elem(second.velocity, 0),
       elem(first.velocity, 1) - elem(second.velocity, 1),
       elem(first.velocity, 2) - elem(second.velocity, 2)}

    q =
      {elem(first.position, 0) - elem(second.position, 0),
       elem(first.position, 1) - elem(second.position, 1),
       elem(first.position, 2) - elem(second.position, 2)}

    rhs =
      first.position
      |> cross_3d(first.velocity)
      |> subtract(cross_3d(second.position, second.velocity))

    {dx, dy, dz} = d
    {qx, qy, qz} = q
    {rx, ry, rz} = rhs

    [
      {[0, dz, -dy, 0, -qz, qy], rx},
      {[-dz, 0, dx, qz, 0, -qx], ry},
      {[dy, -dx, 0, -qy, qx, 0], rz}
    ]
  end

  defp cross_3d({ax, ay, az}, {bx, by, bz}),
    do: {ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx}

  defp subtract({ax, ay, az}, {bx, by, bz}), do: {ax - bx, ay - by, az - bz}

  # Gauss-Jordan over exact fractions.
  defp solve(rows) do
    rows =
      Enum.map(rows, fn {coefficients, rhs} ->
        Enum.map(coefficients, &fraction(&1, 1)) ++ [fraction(rhs, 1)]
      end)

    {rows, pivots} = reduce(rows, 0, MapSet.new(), %{})

    Enum.map(0..2, fn column ->
      rows |> Enum.at(Map.fetch!(pivots, column)) |> List.last() |> to_integer()
    end)
    |> List.to_tuple()
  end

  defp reduce(rows, column, _taken, pivots) when column > 5, do: {rows, pivots}

  defp reduce(rows, column, taken, pivots) do
    pivot =
      rows
      |> Enum.with_index()
      |> Enum.find(fn {row, position} ->
        not MapSet.member?(taken, position) and not zero?(Enum.at(row, column))
      end)

    case pivot do
      nil ->
        reduce(rows, column + 1, taken, pivots)

      {row, position} ->
        row = normalise(row, column)

        rows =
          rows
          |> Enum.with_index()
          |> Enum.map(fn {other, index} ->
            if index == position, do: row, else: eliminate_row(other, row, column)
          end)

        reduce(
          rows,
          column + 1,
          MapSet.put(taken, position),
          Map.put(pivots, column, position)
        )
    end
  end

  defp normalise(row, column) do
    divisor = Enum.at(row, column)
    Enum.map(row, &divide(&1, divisor))
  end

  defp eliminate_row(row, pivot, column) do
    factor = Enum.at(row, column)

    Enum.zip_with(row, pivot, fn value, pivot_value ->
      subtract_fractions(value, multiply(pivot_value, factor))
    end)
  end

  defp fraction(numerator, denominator) when denominator < 0,
    do: fraction(-numerator, -denominator)

  defp fraction(numerator, denominator) do
    divisor = Integer.gcd(numerator, denominator)

    if divisor == 0 do
      {0, 1}
    else
      {div(numerator, divisor), div(denominator, divisor)}
    end
  end

  defp zero?({numerator, _denominator}), do: numerator == 0
  defp add({a, b}, {c, d}), do: fraction(a * d + c * b, b * d)
  defp subtract_fractions(first, second), do: add(first, {-elem(second, 0), elem(second, 1)})
  defp multiply({a, b}, {c, d}), do: fraction(a * c, b * d)
  defp divide({a, b}, {c, d}), do: fraction(a * d, b * c)
  defp to_integer({numerator, denominator}), do: div(numerator, denominator)
end
