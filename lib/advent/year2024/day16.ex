defmodule Advent.Year2024.Day16 do
  alias AocKit.Parse

  @doc """
  Lowest score to reach the end of the maze.
  """
  def part1(input) do
    grid = parse_input(input)

    from_start = distances(grid, [{0, {grid.start, {1, 0}}}], &moves/3)

    directions()
    |> Enum.map(&Map.fetch!(from_start, {grid.end, &1}))
    |> Enum.min()
  end

  @doc """
  How many tiles are on at least one of the best paths.
  """
  def part2(input) do
    grid = parse_input(input)
    from_start = distances(grid, [{0, {grid.start, {1, 0}}}], &moves/3)

    from_end =
      distances(grid, Enum.map(directions(), &{0, {grid.end, &1}}), &previous_moves/3)

    best = directions() |> Enum.map(&Map.fetch!(from_start, {grid.end, &1})) |> Enum.min()

    from_start
    |> Enum.filter(fn {state, score} -> score + Map.get(from_end, state, :infinity) == best end)
    |> Enum.map(fn {{position, _direction}, _score} -> position end)
    |> Enum.uniq()
    |> length()
  end

  defp directions, do: [{1, 0}, {-1, 0}, {0, 1}, {0, -1}]

  defp distances(grid, initial, expand) do
    initial
    |> Enum.reduce(%{}, fn {score, state}, best -> Map.put(best, state, score) end)
    |> then(fn best -> walk(grid, best, initial, expand) end)
  end

  defp walk(_grid, best, [], _expand), do: best

  defp walk(grid, best, queue, expand) do
    {score, state} = Enum.min_by(queue, &elem(&1, 0))
    queue = List.delete(queue, {score, state})

    if Map.get(best, state) != score do
      walk(grid, best, queue, expand)
    else
      next =
        for {neighbour, cost} <- expand.(grid, state, score),
            score + cost < Map.get(best, neighbour, :infinity) do
          {score + cost, neighbour}
        end

      best =
        Enum.reduce(next, best, fn {new_score, key}, best -> Map.put(best, key, new_score) end)

      walk(grid, best, queue ++ next, expand)
    end
  end

  # Moving forward costs 1, turning in place costs 1000.
  defp moves(grid, {position, direction}, _score) do
    {dx, dy} = direction
    {x, y} = position
    ahead = {x + dx, y + dy}

    forward =
      if MapSet.member?(grid.walls, ahead), do: [], else: [{{ahead, direction}, 1}]

    turns =
      for turned <- [{-dy, dx}, {dy, -dx}], do: {{position, turned}, 1000}

    forward ++ turns
  end

  # The same moves, backwards: which states could have led to this one.
  defp previous_moves(grid, {position, direction}, _score) do
    {dx, dy} = direction
    {x, y} = position
    came_from = {x - dx, y - dy}

    backward =
      if MapSet.member?(grid.walls, came_from),
        do: [],
        else: [{{came_from, direction}, 1}]

    turns = for turned <- [{-dy, dx}, {dy, -dx}], do: {{position, turned}, 1000}

    backward ++ turns
  end

  defp parse_input(input) do
    grid = input |> Parse.lines() |> Enum.map(&String.codepoints/1)

    walls =
      for {row, y} <- Enum.with_index(grid),
          {cell, x} <- Enum.with_index(row),
          cell == "#",
          into: MapSet.new(),
          do: {x, y}

    start = find(grid, "S")
    end_position = find(grid, "E")

    %{walls: walls, start: start, end: end_position}
  end

  defp find(grid, cell) do
    grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
      row
      |> Enum.with_index()
      |> Enum.filter(fn {c, _} -> c == cell end)
      |> Enum.map(fn {_, x} -> {x, y} end)
    end)
    |> hd()
  end
end
