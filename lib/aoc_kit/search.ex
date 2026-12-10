defmodule AocKit.Search do
  @moduledoc """
  Graph and grid searches over plain states.

  Everything here is driven by functions you pass in, so the same code works for
  grid positions, `{position, direction}` pairs, or puzzle-specific structs:

    * `distances/2` — breadth first, unweighted, multi-source
    * `dijkstra/2` — weighted, needs a priority queue
    * `flood/2` and `components/2` — connected regions
    * `longest_path/3` — depth first over an explicit weighted graph
    * `cycle/2` — where a deterministic walk starts repeating

  Expand functions return the neighbours of a state:

      iex> expansions = fn
      ...>   0 -> [1, 2]
      ...>   n when n < 4 -> [n + 1]
      ...>   _ -> []
      ...> end
      iex> AocKit.Search.distances(0, expansions)
      %{0 => 0, 1 => 1, 2 => 1, 3 => 2, 4 => 3}
  """

  @doc """
  Breadth first distances from one state or a list of states.

  The expand function returns the neighbours of a state; every step costs 1.
  """
  @spec distances(state | [state], (state -> [state])) :: %{state => non_neg_integer()}
        when state: term()
  def distances(starts, expand) do
    starts = List.wrap(starts)
    spread(expand, Map.new(starts, &{&1, 0}), starts, 1)
  end

  defp spread(_expand, distances, [], _level), do: distances

  defp spread(expand, distances, frontier, level) do
    {distances, next} =
      Enum.reduce(frontier, {distances, []}, fn state, {distances, next} ->
        Enum.reduce(expand.(state), {distances, next}, fn neighbour, {distances, next} ->
          if Map.has_key?(distances, neighbour) do
            {distances, next}
          else
            {Map.put(distances, neighbour, level), [neighbour | next]}
          end
        end)
      end)

    spread(expand, distances, Enum.reverse(next), level + 1)
  end

  @doc """
  Counts the states reachable within `steps`, by default only the ones with the
  right parity left over (the "wait a step" rule of stepping puzzles).

      iex> distances = %{a: 0, b: 1, c: 2}
      iex> AocKit.Search.count_within(distances, 2)
      2
      iex> AocKit.Search.count_within(distances, 2, parity: :any)
      3
  """
  @spec count_within(%{state => non_neg_integer()}, non_neg_integer(), keyword()) ::
          non_neg_integer()
        when state: term()
  def count_within(distances, steps, opts \\ []) do
    parity = Keyword.get(opts, :parity, :matching)

    Enum.count(distances, fn {_state, distance} ->
      distance <= steps and (parity == :any or rem(steps - distance, 2) == 0)
    end)
  end

  @doc """
  Cheapest distance to every reachable state, given `{state, cost}` expansions.

      iex> expansions = fn
      ...>   0 -> [{1, 5}, {2, 1}]
      ...>   2 -> [{1, 1}]
      ...>   _ -> []
      ...> end
      iex> AocKit.Search.dijkstra(0, expansions)[1]
      2
  """
  @spec dijkstra(state | [state], (state -> [{state, non_neg_integer()}])) :: %{
          state => non_neg_integer()
        }
        when state: term()
  def dijkstra(starts, expand) do
    starts = List.wrap(starts)
    distances = Map.new(starts, &{&1, 0})

    queue =
      Enum.reduce(starts, :gb_sets.empty(), fn state, queue -> :gb_sets.add({0, state}, queue) end)

    cheapest(expand, distances, queue)
  end

  defp cheapest(expand, distances, queue) do
    if :gb_sets.is_empty(queue) do
      distances
    else
      step_cheapest(expand, distances, queue)
    end
  end

  defp step_cheapest(expand, distances, queue) do
    {{cost, state}, queue} = :gb_sets.take_smallest(queue)

    if cost > Map.get(distances, state, :infinity) do
      cheapest(expand, distances, queue)
    else
      {distances, queue} =
        Enum.reduce(expand.(state), {distances, queue}, fn {next, step}, {distances, queue} ->
          next_cost = cost + step

          if next_cost < Map.get(distances, next, :infinity) do
            {Map.put(distances, next, next_cost), :gb_sets.add({next_cost, next}, queue)}
          else
            {distances, queue}
          end
        end)

      cheapest(expand, distances, queue)
    end
  end

  @doc """
  The connected region around a state, as a `MapSet`.

      iex> AocKit.Search.flood(1, fn
      ...>   3 -> []
      ...>   n -> [n + 1]
      ...> end)
      MapSet.new([1, 2, 3])
  """
  @spec flood(state, (state -> [state])) :: MapSet.t() when state: term()
  def flood(start, neighbours) do
    walk(neighbours, [start], MapSet.new([start]))
  end

  defp walk(_neighbours, [], region), do: region

  defp walk(neighbours, [state | pending], region) do
    next =
      state
      |> neighbours.()
      |> Enum.reject(&MapSet.member?(region, &1))

    walk(neighbours, pending ++ next, Enum.reduce(next, region, &MapSet.put(&2, &1)))
  end

  @doc """
  Every connected region among `states`, using the library's own flood fill.
  """
  @spec components([state], (state -> [state])) :: [MapSet.t()] when state: term()
  def components(states, neighbours) do
    components(states, neighbours, MapSet.new(), [])
  end

  defp components([], _neighbours, _seen, regions), do: Enum.reverse(regions)

  defp components([state | rest], neighbours, seen, regions) do
    if MapSet.member?(seen, state) do
      components(rest, neighbours, seen, regions)
    else
      region = flood(state, neighbours)
      components(rest, neighbours, MapSet.union(seen, region), [region | regions])
    end
  end

  @doc """
  Longest simple path between two nodes of a weighted graph, or `nil`.

      iex> edges = %{a: [{:b, 2}, {:c, 1}], b: [{:c, 5}], c: []}
      iex> AocKit.Search.longest_path(edges, :a, :c)
      7
  """
  @spec longest_path(%{node => [{node, non_neg_integer()}]}, node, node) ::
          non_neg_integer() | nil
        when node: term()
  def longest_path(edges, start, finish) do
    longest(edges, start, finish, MapSet.new([start]))
  end

  defp longest(_edges, finish, finish, _visited), do: 0

  defp longest(edges, state, finish, visited) do
    edges
    |> Map.get(state, [])
    |> Enum.reject(fn {next, _distance} -> MapSet.member?(visited, next) end)
    |> Enum.map(fn {next, distance} ->
      case longest(edges, next, finish, MapSet.put(visited, next)) do
        nil -> nil
        rest -> distance + rest
      end
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.max(fn -> nil end)
  end

  @doc """
  Where a deterministic walk starts repeating: `{first repeat step, period}`.

      iex> AocKit.Search.cycle(0, fn n -> rem(n + 1, 3) end)
      {0, 3}

      iex> AocKit.Search.cycle(5, fn n -> if n == 5, do: 6, else: 5 end)
      {0, 2}
  """
  @spec cycle(state, (state -> state)) :: {non_neg_integer(), pos_integer()} when state: term()
  def cycle(state, step) do
    follow(state, step, %{}, 0)
  end

  defp follow(state, step, seen, index) do
    case Map.fetch(seen, state) do
      {:ok, first} -> {first, index - first}
      :error -> follow(step.(state), step, Map.put(seen, state, index), index + 1)
    end
  end
end
