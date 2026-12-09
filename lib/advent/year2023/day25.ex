defmodule Advent.Year2023.Day25 do
  alias AocKit.Parse

  @doc """
  Product of the two group sizes after cutting the three wires.
  """
  def part1(input) do
    graph = parse_input(input)
    nodes = graph |> Map.keys() |> Enum.sort()
    source = hd(nodes)

    Enum.find_value(Enum.drop(nodes, 1), fn target ->
      {flow, capacities} = max_flow(graph, source, target, 4)

      if flow == 3 do
        side = reachable(graph, capacities, source)
        MapSet.size(side) * (length(nodes) - MapSet.size(side))
      end
    end)
  end

  # Unit capacity max flow (Edmonds-Karp). The residual graph after the flow
  # gives the minimum cut, which is the set of wires to remove.
  defp max_flow(graph, source, target, limit) do
    capacities =
      Enum.reduce(graph, %{}, fn {node, neighbours}, capacities ->
        Enum.reduce(neighbours, capacities, fn neighbour, capacities ->
          capacities |> Map.put({node, neighbour}, 1) |> Map.put({neighbour, node}, 1)
        end)
      end)

    flow(graph, capacities, source, target, 0, limit)
  end

  defp flow(graph, capacities, source, target, total, limit) do
    case path(graph, capacities, source, target) do
      nil ->
        {total, capacities}

      path ->
        capacities =
          path
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.reduce(capacities, fn [from, to], capacities ->
            capacities
            |> Map.update!({from, to}, &(&1 - 1))
            |> Map.update!({to, from}, &(&1 + 1))
          end)

        if total + 1 >= limit,
          do: {total + 1, capacities},
          else: flow(graph, capacities, source, target, total + 1, limit)
    end
  end

  defp path(graph, capacities, source, target) do
    search(graph, capacities, [source], %{source => nil}, target)
  end

  defp search(_graph, _capacities, [], _parents, _target), do: nil

  defp search(graph, capacities, [node | pending], parents, target) do
    neighbours =
      graph
      |> Map.fetch!(node)
      |> Enum.filter(&(Map.fetch!(capacities, {node, &1}) > 0))
      |> Enum.reject(&Map.has_key?(parents, &1))

    cond do
      target in neighbours ->
        Enum.reverse([target | trace(parents, node)])

      true ->
        parents = Enum.reduce(neighbours, parents, &Map.put(&2, &1, node))
        search(graph, capacities, pending ++ neighbours, parents, target)
    end
  end

  defp trace(_parents, nil), do: []
  defp trace(parents, node), do: [node | trace(parents, Map.fetch!(parents, node))]

  defp reachable(graph, capacities, source) do
    walk(graph, capacities, [source], MapSet.new([source]))
  end

  defp walk(_graph, _capacities, [], seen), do: seen

  defp walk(graph, capacities, [node | pending], seen) do
    neighbours =
      graph
      |> Map.fetch!(node)
      |> Enum.filter(&(Map.fetch!(capacities, {node, &1}) > 0))
      |> Enum.reject(&MapSet.member?(seen, &1))

    walk(
      graph,
      capacities,
      pending ++ neighbours,
      Enum.reduce(neighbours, seen, &MapSet.put(&2, &1))
    )
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.reduce(%{}, fn line, graph ->
      [name, neighbours] = String.split(line, ": ")
      neighbours = String.split(neighbours, " ")

      graph = Map.update(graph, name, neighbours, &Enum.uniq(neighbours ++ &1))

      Enum.reduce(neighbours, graph, fn neighbour, graph ->
        Map.update(graph, neighbour, [name], &Enum.uniq([name | &1]))
      end)
    end)
  end
end
