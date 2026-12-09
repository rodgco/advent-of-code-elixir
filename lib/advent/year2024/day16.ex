defmodule Advent.Year2024.Day16 do
  @doc """
  Lowest score to reach the end of the maze.
  """
  def part1(input) do
    grid = parse_input(input)

    best_scores(grid)
    |> Map.fetch!(grid.end)
    |> Enum.min()
  end

  def part2(input) do
    input
  end

  @doc false
  # Scores for reaching each position from each direction.
  def best_scores(grid) do
    start = {grid.start, {1, 0}}

    dijkstra(grid, %{start => 0}, [{0, start}], %{})
  end

  defp dijkstra(_grid, _scores, [], final), do: final

  defp dijkstra(grid, scores, queue, final) do
    {score, {position, direction} = node} = Enum.min_by(queue, &elem(&1, 0))
    queue = List.delete(queue, {score, node})

    if Map.get(scores, node) == score do
      final = Map.update(final, position, [score], &[score | &1])

      next =
        for {neighbour, direction, cost} <- moves(grid, position, direction),
            score + cost < Map.get(scores, {neighbour, direction}, :infinity) do
          {score + cost, {neighbour, direction}}
        end

      scores =
        Enum.reduce(next, scores, fn {new_score, key}, scores ->
          Map.put(scores, key, new_score)
        end)

      dijkstra(grid, scores, queue ++ next, final)
    else
      dijkstra(grid, scores, queue, final)
    end
  end

  defp moves(grid, {x, y}, direction) do
    {dx, dy} = direction
    forward = {{x + dx, y + dy}, direction, 1}

    turns =
      for turned <- [{-dy, dx}, {dy, -dx}],
          position = {x, y},
          not MapSet.member?(grid.walls, position),
          do: {position, turned, 1000}

    [forward | turns]
    |> Enum.reject(fn {position, _direction, _cost} -> MapSet.member?(grid.walls, position) end)
  end

  defp parse_input(input) do
    grid = input |> String.split("\n", trim: true) |> Enum.map(&String.codepoints/1)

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
