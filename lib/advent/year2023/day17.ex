defmodule Advent.Year2023.Day17 do
  alias AocKit.Parse

  @doc """
  Least heat loss with moves of one to three steps before turning.
  """
  def part1(input) do
    input
    |> parse_input()
    |> least_loss(1, 3)
  end

  defp least_loss(grid, min_run, max_run) do
    width = grid |> Map.keys() |> Enum.map(&elem(&1, 0)) |> Enum.max() |> Kernel.+(1)
    height = grid |> Map.keys() |> Enum.map(&elem(&1, 1)) |> Enum.max() |> Kernel.+(1)

    start = {0, 0}
    finish = {width - 1, height - 1}

    initial =
      for direction <- [{1, 0}, {0, 1}],
          next = add(start, direction),
          Map.has_key?(grid, next),
          do: {Map.fetch!(grid, next), next, direction, 1}

    queue = Enum.reduce(initial, :gb_sets.empty(), &:gb_sets.add/2)

    distances =
      Map.new(initial, fn {cost, position, direction, run} ->
        {{position, direction, run}, cost}
      end)

    search(grid, finish, min_run, max_run, queue, distances)
  end

  defp search(grid, finish, min_run, max_run, queue, distances) do
    if :gb_sets.is_empty(queue) do
      nil
    else
      walk(grid, finish, min_run, max_run, queue, distances)
    end
  end

  defp walk(grid, finish, min_run, max_run, queue, distances) do
    {{cost, position, direction, run}, queue} = :gb_sets.take_smallest(queue)

    if position == finish and run >= min_run do
      cost
    else
      {queue, distances} =
        grid
        |> moves(position, direction, run, min_run, max_run)
        |> Enum.reduce({queue, distances}, fn {next, next_direction, next_run},
                                              {queue, distances} ->
          next_cost = cost + Map.fetch!(grid, next)

          if next_cost < Map.get(distances, {next, next_direction, next_run}, :infinity) do
            {:gb_sets.add({next_cost, next, next_direction, next_run}, queue),
             Map.put(distances, {next, next_direction, next_run}, next_cost)}
          else
            {queue, distances}
          end
        end)

      search(grid, finish, min_run, max_run, queue, distances)
    end
  end

  defp moves(grid, {x, y}, {dx, dy}, run, min_run, max_run) do
    turns =
      if run >= min_run do
        for {ndx, ndy} <- [{dy, -dx}, {-dy, dx}],
            next = {x + ndx, y + ndy},
            Map.has_key?(grid, next),
            do: {next, {ndx, ndy}, 1}
      else
        []
      end

    straight =
      if run < max_run do
        next = {x + dx, y + dy}
        if Map.has_key?(grid, next), do: [{next, {dx, dy}, run + 1}], else: []
      else
        []
      end

    turns ++ straight
  end

  defp add({x, y}, {dx, dy}), do: {x + dx, y + dy}

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> String.codepoints()
      |> Enum.with_index()
      |> Enum.map(fn {cost, x} -> {{x, y}, String.to_integer(cost)} end)
    end)
    |> Map.new()
  end

  @doc """
  Least heat loss with moves of four to ten steps before turning.
  """
  def part2(input) do
    input
    |> parse_input()
    |> least_loss(4, 10)
  end
end
