defmodule Advent.Year2026.Day10 do
  alias AocKit.Grid
  alias AocKit.Parse

  @directions [{0, -1}, {1, 0}, {0, 1}, {-1, 0}]
  @unreachable 1_000_000_000_000
  @infinity 1_000_000_000_000_000_000

  @doc """
  Returns the product of the fewest instructions for every region.
  """
  def part1(input) do
    input
    |> Parse.blocks()
    |> Enum.map(&region_min_instructions/1)
    |> Enum.product()
  end

  @doc """
  Returns the product of the fewest broadcast instructions for every region.

  Each instruction moves every robot that can move in that direction. The
  search state is the tuple of all robot positions, and the heuristic is the
  largest distance any robot still has to travel to reach a shelter.
  """
  def part2(input) do
    input
    |> Parse.blocks()
    |> Enum.map(&region_broadcast_instructions/1)
    |> Enum.product()
  end

  # Part one

  defp region_min_instructions(region) do
    grid = Grid.parse(region)
    robots = positions(grid, "@")
    shelters = positions(grid, "S")

    robots
    |> Enum.map(fn robot ->
      distances = distances_from(grid, [robot])

      Enum.map(shelters, fn shelter ->
        Map.get(distances, shelter, @unreachable)
      end)
    end)
    |> min_assignment()
  end

  defp positions(grid, tile) do
    for {position, cell} <- grid.cells, cell == tile, do: position
  end

  defp distances_from(grid, starts) do
    queue = :queue.from_list(starts)
    distances = Map.new(starts, &{&1, 0})

    expand(grid, queue, distances)
  end

  defp expand(grid, queue, distances) do
    case :queue.out(queue) do
      {:empty, _queue} ->
        distances

      {{:value, position}, queue} ->
        distance = Map.fetch!(distances, position)

        {queue, distances} =
          Enum.reduce(Grid.cardinal(position), {queue, distances}, fn neighbour,
                                                                      {queue, distances} ->
            cell = Grid.at(grid, neighbour)

            if cell != nil and cell != "#" and not Map.has_key?(distances, neighbour) do
              {:queue.in(neighbour, queue), Map.put(distances, neighbour, distance + 1)}
            else
              {queue, distances}
            end
          end)

        expand(grid, queue, distances)
    end
  end

  # Hungarian algorithm for a rectangular cost matrix with at least as many
  # columns (shelters) as rows (robots).
  defp min_assignment(costs) do
    rows = length(costs)
    columns = costs |> hd() |> length()

    if rows > columns do
      raise "more robots than shelters"
    end

    cost = costs |> Enum.map(&List.to_tuple/1) |> List.to_tuple()

    {_u, _v, p} =
      Enum.reduce(1..rows, {%{0 => 0}, %{0 => 0}, %{0 => 0}}, fn row, {u, v, p} ->
        {j0, u, v, p, way} =
          augment(row, 0, u, v, p, %{}, %{}, %{}, cost, columns)

        {u, v, apply_way(j0, p, way)}
      end)

    for column <- 1..columns,
        row = Map.get(p, column, 0),
        row > 0,
        reduce: 0 do
      total -> total + elem(elem(cost, row - 1), column - 1)
    end
  end

  defp augment(row, j0, u, v, p, way, minv, used, cost, columns) do
    p = Map.put(p, 0, row)
    used = Map.put(used, j0, true)
    i0 = Map.fetch!(p, j0)

    {delta, j1, minv, way} =
      Enum.reduce(1..columns, {@infinity, 0, minv, way}, fn column, {delta, j1, minv, way} ->
        if Map.get(used, column, false) do
          {delta, j1, minv, way}
        else
          current =
            elem(elem(cost, i0 - 1), column - 1) -
              Map.get(u, i0, 0) - Map.get(v, column, 0)

          previous = Map.get(minv, column, @infinity)
          minv = Map.put(minv, column, min(current, previous))
          way = if current < previous, do: Map.put(way, column, j0), else: way
          value = Map.fetch!(minv, column)

          if value < delta do
            {value, column, minv, way}
          else
            {delta, j1, minv, way}
          end
        end
      end)

    {u, v} =
      Enum.reduce(0..columns, {u, v}, fn column, {u, v} ->
        if Map.get(used, column, false) do
          row = Map.fetch!(p, column)

          {Map.update(u, row, delta, &(&1 + delta)), Map.update(v, column, -delta, &(&1 - delta))}
        else
          {u, v}
        end
      end)

    minv =
      Enum.reduce(1..columns, minv, fn column, minv ->
        if Map.get(used, column, false) do
          minv
        else
          Map.update(minv, column, -delta, &(&1 - delta))
        end
      end)

    if Map.get(p, j1, 0) == 0 do
      {j1, u, v, p, way}
    else
      augment(row, j1, u, v, p, way, minv, used, cost, columns)
    end
  end

  defp apply_way(0, p, _way), do: p

  defp apply_way(j0, p, way) do
    j1 = Map.fetch!(way, j0)
    apply_way(j1, Map.put(p, j0, Map.fetch!(p, j1)), way)
  end

  # Part two

  defp region_broadcast_instructions(region) do
    grid = Grid.parse(region)
    robots = positions(grid, "@")
    shelters = positions(grid, "S")

    distances = distances_from(grid, shelters)
    start = List.to_tuple(robots)
    goal = MapSet.new(shelters)

    if all_in_shelters?(start, goal) do
      0
    else
      heuristic = heuristic(start, distances)
      queue = :gb_sets.singleton({heuristic, -0, start})

      search(grid, queue, %{start => 0}, MapSet.new(), goal, distances)
    end
  end

  defp search(grid, queue, best, closed, goal, distances) do
    {{_estimate, _negative_cost, state}, queue} = :gb_sets.take_smallest(queue)

    if MapSet.member?(closed, state) do
      search(grid, queue, best, closed, goal, distances)
    else
      cost = Map.fetch!(best, state)

      if all_in_shelters?(state, goal) do
        cost
      else
        closed = MapSet.put(closed, state)

        {queue, best} =
          Enum.reduce(@directions, {queue, best}, fn direction, {queue, best} ->
            case move(grid, state, direction) do
              nil ->
                {queue, best}

              next ->
                next_cost = cost + 1

                if not MapSet.member?(closed, next) and
                     next_cost < Map.get(best, next, @unreachable) do
                  estimate = next_cost + heuristic(next, distances)

                  {:gb_sets.add({estimate, -next_cost, next}, queue),
                   Map.put(best, next, next_cost)}
                else
                  {queue, best}
                end
            end
          end)

        search(grid, queue, best, closed, goal, distances)
      end
    end
  end

  # A blocked robot stays put. Two robots trying to enter the same tile would
  # mean a collision, so that instruction is not a transition at all.
  defp move(grid, state, {dx, dy}) do
    occupied = MapSet.new(Tuple.to_list(state))

    next =
      for position <- Tuple.to_list(state) do
        {x, y} = position
        target = {x + dx, y + dy}
        cell = Grid.at(grid, target)

        if cell != nil and cell != "#" and not MapSet.member?(occupied, target) do
          target
        else
          position
        end
      end

    if length(Enum.uniq(next)) == length(next) do
      List.to_tuple(next)
    end
  end

  defp heuristic(state, distances) do
    state
    |> Tuple.to_list()
    |> Enum.reduce(0, fn position, largest ->
      max(largest, Map.fetch!(distances, position))
    end)
  end

  defp all_in_shelters?(state, goal) do
    state
    |> Tuple.to_list()
    |> Enum.all?(&MapSet.member?(goal, &1))
  end
end
