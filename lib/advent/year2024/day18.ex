defmodule Advent.Year2024.Day18 do
  alias AocKit.Parse

  @doc """
  Shortest path after the first 1024 bytes have fallen.
  """
  def part1(input), do: shortest_path(parse_input(input), 1024, 70)

  @doc """
  Coordinates of the first byte that blocks the exit, as `"x,y"`.
  """
  def part2(input) do
    bytes = parse_input(input)

    bytes
    |> Enum.with_index(1)
    |> Enum.drop(1024)
    |> Enum.find_value(fn {byte, count} ->
      if shortest_path(bytes, count, 70) == nil do
        {x, y} = byte
        "#{x},#{y}"
      end
    end)
  end

  @doc false
  def shortest_path(bytes, count, size) do
    walls = bytes |> Enum.take(count) |> MapSet.new()

    case distance(walls, size) do
      nil -> nil
      distance -> distance
    end
  end

  defp distance(walls, size) do
    start = {0, 0}
    finish = {size, size}
    walk(walls, [{start, 0}], MapSet.new([start]), finish)
  end

  defp walk(_walls, [], _seen, _finish), do: nil

  defp walk(walls, [{position, steps} | pending], seen, finish) do
    if position == finish do
      steps
    else
      next =
        position
        |> neighbours()
        |> Enum.reject(fn {x, y} ->
          x < 0 or y < 0 or x > elem(finish, 0) or y > elem(finish, 1) or
            MapSet.member?(walls, {x, y}) or MapSet.member?(seen, {x, y})
        end)

      seen = Enum.reduce(next, seen, &MapSet.put(&2, &1))
      walk(walls, pending ++ Enum.map(next, &{&1, steps + 1}), seen, finish)
    end
  end

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.map(fn line ->
      [x, y] = String.split(line, ",")
      {String.to_integer(x), String.to_integer(y)}
    end)
  end
end
