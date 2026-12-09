defmodule Advent.Year2023.Day23 do
  alias AocKit.Parse

  @slopes %{?^ => {0, -1}, ?v => {0, 1}, ?< => {-1, 0}, ?> => {1, 0}}

  @doc """
  Longest hike when the slopes force a direction.
  """
  def part1(input), do: input |> build_graph(true) |> walk()

  defp walk(graph) do
    longest(graph, graph.start, MapSet.new([graph.start]))
  end

  defp longest(graph, node, visited) do
    graph.edges
    |> Map.get(node, [])
    |> Enum.reject(fn {next, _distance} -> MapSet.member?(visited, next) end)
    |> Enum.map(fn {next, distance} ->
      if next == graph.finish do
        distance
      else
        case longest(graph, next, MapSet.put(visited, next)) do
          nil -> nil
          length -> distance + length
        end
      end
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.max(fn -> nil end)
  end

  # Only junctions matter: the paths between them are single corridors, so the
  # maze collapses into a small graph.
  defp build_graph(input, slopes?) do
    maze = parse_input(input)

    nodes =
      maze.cells
      |> Map.keys()
      |> Enum.filter(fn position ->
        position in [maze.start, maze.finish] or junction?(maze, position)
      end)
      |> MapSet.new()

    graph = Map.merge(maze, %{nodes: nodes})

    edges =
      Map.new(nodes, fn node ->
        {node, node |> neighbours() |> Enum.flat_map(&edge(graph, node, &1, slopes?))}
      end)

    Map.merge(graph, %{edges: edges})
  end

  defp edge(graph, node, neighbour, slopes?) do
    case trace(graph, neighbour, node, 1, slopes?) do
      nil -> []
      {reached, distance} -> [{reached, distance}]
    end
  end

  defp trace(graph, current, previous, distance, slopes?) do
    cell = Map.get(graph.cells, current)

    cond do
      is_nil(cell) ->
        nil

      MapSet.member?(graph.nodes, current) and current != previous ->
        {current, distance}

      slopes? and Map.has_key?(@slopes, cell) ->
        next = add(current, Map.fetch!(@slopes, cell))
        if Map.has_key?(graph.cells, next), do: trace(graph, next, current, distance + 1, slopes?)

      true ->
        current
        |> neighbours()
        |> Enum.reject(&(&1 == previous))
        |> Enum.filter(&Map.has_key?(graph.cells, &1))
        |> case do
          [next] -> trace(graph, next, current, distance + 1, slopes?)
          _ -> nil
        end
    end
  end

  defp junction?(maze, position) do
    Enum.count(neighbours(position), &Map.has_key?(maze.cells, &1)) >= 3
  end

  defp add({x, y}, {dx, dy}), do: {x + dx, y + dy}

  defp neighbours({x, y}), do: [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}]

  @doc false
  def parse_input(input) do
    rows = input |> Parse.lines() |> Enum.map(&String.to_charlist/1)

    cells =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          cell != ?#,
          into: %{},
          do: {{x, y}, cell}

    %{cells: cells, start: {1, 0}, finish: {length(rows |> hd()) - 2, length(rows) - 1}}
  end

  @doc """
  Longest hike when the slopes are ignored.
  """
  def part2(input), do: input |> build_graph(false) |> walk()
end
