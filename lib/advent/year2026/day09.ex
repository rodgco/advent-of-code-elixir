defmodule Advent.Year2026.Day09 do
  alias AocKit.Grid

  @directions %{up: {0, -1}, down: {0, 1}, left: {-1, 0}, right: {1, 0}}
  @opposite %{up: :down, down: :up, left: :right, right: :left}

  @connections %{
    "|" => MapSet.new([:up, :down]),
    "-" => MapSet.new([:left, :right]),
    "F" => MapSet.new([:down, :right]),
    "7" => MapSet.new([:down, :left]),
    "L" => MapSet.new([:up, :right]),
    "J" => MapSet.new([:up, :left])
  }

  @base_time %{"|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13}

  @doc """
  Returns the print time of the board with every trace that can be deduced.
  """
  def part1(input) do
    input
    |> Grid.parse()
    |> deduce()
    |> print_time()
  end

  @doc """
  Returns the print time of the fully repaired board, the single closed circuit.

  The traces that are already known form disjoint paths. The damaged traces
  split into small regions, each of which has to route the path ends of those
  fragments to each other. Every region is solved on its own, then the pairings
  are chosen so that all the fragments end up in one circuit instead of
  several smaller loops.
  """
  def part2(input) do
    grid = input |> Grid.parse() |> deduce()

    {fragment_of, fragment_count} = fragments(grid)
    ports = loose_ports(grid, fragment_of)
    regions = regions(grid, ports)
    chosen = choose(regions, fragment_count)

    grid
    |> fill(regions, chosen)
    |> print_time()
  end

  # Deduction, part one

  # Repeatedly fills in damaged traces whose shape is forced by their
  # neighbours, until a pass adds nothing new.
  defp deduce(grid) do
    deductions =
      for {position, "."} <- grid.cells,
          shape = forced_shape(grid, position),
          shape != nil,
          into: %{},
          do: {position, shape}

    if deductions == %{} do
      grid
    else
      grid =
        Enum.reduce(deductions, grid, fn {position, shape}, grid ->
          Grid.put(grid, position, shape)
        end)

      deduce(grid)
    end
  end

  # A damaged trace is forced when exactly two directions can connect to it:
  # directions whose neighbour already points here, plus directions whose
  # neighbour is still damaged. If two neighbours already point here, those are
  # the two connections no matter what else is around.
  defp forced_shape(grid, position) do
    {incoming, available} =
      Enum.reduce(@directions, {[], []}, fn {direction, offset}, {incoming, available} ->
        neighbour = Grid.at(grid, Grid.move(position, offset))

        cond do
          neighbour == "." ->
            {incoming, [direction | available]}

          trace?(neighbour) ->
            if MapSet.member?(@connections[neighbour], @opposite[direction]),
              do: {[direction | incoming], available},
              else: {incoming, available}

          true ->
            {incoming, available}
        end
      end)

    candidate_directions =
      case length(incoming) do
        2 ->
          incoming

        count when count in 0..1 and length(incoming) + length(available) == 2 ->
          incoming ++ available

        _ ->
          nil
      end

    if candidate_directions, do: shape_for(candidate_directions)
  end

  defp shape_for(directions) do
    directions = MapSet.new(directions)

    Enum.find_value(@connections, fn {shape, connections} ->
      if connections == directions, do: shape
    end)
  end

  defp trace?(cell), do: is_map_key(@connections, cell)

  # Repair, part two

  # The known traces, split into the paths they form when following their
  # connections.
  defp fragments(grid) do
    positions = for {position, cell} <- grid.cells, trace?(cell), do: position
    adjacency = trace_adjacency(grid, positions)

    {ids, components} = components(positions, adjacency)
    {ids, length(components)}
  end

  defp trace_adjacency(grid, positions) do
    Map.new(positions, fn position ->
      neighbours =
        for direction <- @connections[grid.cells[position]],
            neighbour = Grid.move(position, @directions[direction]),
            cell = Grid.at(grid, neighbour),
            trace?(cell),
            MapSet.member?(@connections[cell], @opposite[direction]),
            do: neighbour

      {position, neighbours}
    end)
  end

  # Every trace connection that ends at a damaged tile. The port records where
  # the trace enters the region, from which side, and which fragment it belongs
  # to.
  defp loose_ports(grid, fragment_of) do
    for {position, cell} <- grid.cells,
        trace?(cell),
        direction <- @connections[cell],
        neighbour = Grid.move(position, @directions[direction]),
        Grid.at(grid, neighbour) == "." do
      {neighbour, @opposite[direction], Map.fetch!(fragment_of, position)}
    end
  end

  defp regions(grid, ports) do
    positions = for {position, "."} <- grid.cells, do: position
    cells = MapSet.new(positions)

    adjacency =
      Map.new(positions, fn position ->
        {position, Enum.filter(Grid.cardinal(position), &MapSet.member?(cells, &1))}
      end)

    {_, components} = components(positions, adjacency)

    components
    |> Enum.with_index()
    |> Enum.map(fn {cells, id} ->
      region_ports = Enum.filter(ports, fn {cell, _, _} -> MapSet.member?(cells, cell) end)

      %{
        id: id,
        cells: cells,
        ports: region_ports,
        options: region_options(cells, region_ports)
      }
    end)
  end

  # All the ways to route the ports through a region, one option per distinct
  # pairing of ports.
  defp region_options(cells, ports) do
    port_count = Enum.frequencies_by(ports, fn {cell, _, _} -> cell end)
    required = Map.new(cells, fn cell -> {cell, 2 - Map.get(port_count, cell, 0)} end)

    if Enum.any?(required, fn {_, degree} -> degree < 0 or degree > 2 end) do
      []
    else
      ordered = Enum.sort_by(cells, fn {x, y} -> {y, x} end)
      index = ordered |> Enum.with_index() |> Map.new()

      ordered
      |> enumerate_edges(required, index, 0, %{}, MapSet.new())
      |> Enum.map(&pairing(&1, cells, ports))
      |> Enum.reject(&is_nil/1)
      |> Enum.reduce(%{}, fn {pairing, edges}, options ->
        Map.put_new(options, pairing, edges)
      end)
      |> Enum.map(fn {pairing, edges} -> %{pairing: pairing, edges: edges} end)
    end
  end

  # Picks the internal edges of a region so that every cell reaches degree two,
  # counting its ports.
  defp enumerate_edges(cells, required, index, i, counts, edges) do
    if i == length(cells) do
      if Enum.all?(cells, fn cell -> Map.get(counts, cell, 0) == required[cell] end) do
        [edges]
      else
        []
      end
    else
      cell = Enum.at(cells, i)
      need = required[cell] - Map.get(counts, cell, 0)

      candidates =
        [{1, 0}, {0, 1}]
        |> Enum.map(&Grid.move(cell, &1))
        |> Enum.filter(fn neighbour ->
          Map.has_key?(index, neighbour) and index[neighbour] > i and
            Map.get(counts, neighbour, 0) < required[neighbour]
        end)

      if need < 0 or need > length(candidates) do
        []
      else
        for combination <- combinations(candidates, need),
            edges =
              Enum.reduce(combination, edges, fn neighbour, edges ->
                MapSet.put(edges, edge(cell, neighbour))
              end),
            counts =
              Enum.reduce(combination, counts, fn neighbour, counts ->
                counts
                |> Map.update(cell, 1, &(&1 + 1))
                |> Map.update(neighbour, 1, &(&1 + 1))
              end),
            solution <- enumerate_edges(cells, required, index, i + 1, counts, edges),
            do: solution
      end
    end
  end

  defp combinations(_list, 0), do: [[]]
  defp combinations([], _n), do: []

  defp combinations([head | tail], n) do
    combinations(tail, n - 1)
    |> Enum.map(&[head | &1])
    |> Kernel.++(combinations(tail, n))
  end

  # The ports each component of the chosen edges connects, read as a pairing of
  # fragments. A component without ports would be a separate loop of damaged
  # traces, which can never be part of the single circuit.
  defp pairing(edges, cells, ports) do
    fragments_by_cell =
      Enum.group_by(ports, fn {cell, _, _} -> cell end, fn {_, _, fragment} -> fragment end)

    adjacency = edge_adjacency(edges)
    {_, components} = components(MapSet.to_list(cells), adjacency)

    pairs =
      Enum.map(components, fn component ->
        fragments =
          component
          |> Enum.flat_map(&Map.get(fragments_by_cell, &1, []))

        case fragments do
          [first, second] -> {min(first, second), max(first, second)}
          _ -> nil
        end
      end)

    if Enum.any?(pairs, &is_nil/1) do
      nil
    else
      {Enum.sort(pairs), edges}
    end
  end

  defp edge_adjacency(edges) do
    Enum.reduce(edges, %{}, fn {first, second}, adjacency ->
      adjacency
      |> Map.update(first, [second], &[second | &1])
      |> Map.update(second, [first], &[first | &1])
    end)
  end

  defp edge({x1, y1} = first, {x2, y2} = second) when {x1, y1} <= {x2, y2}, do: {first, second}
  defp edge(first, second), do: {second, first}

  # Chooses one pairing per region so that the fragments form one circuit.
  defp choose(regions, fragment_count) do
    case search(regions, %{}, fragment_count, []) do
      {:ok, chosen} -> Map.new(chosen)
      :fail -> raise "no single circuit repair found"
    end
  end

  # Nothing left to repair: the fragments already have to be one circuit.
  defp search([], parent, fragment_count, chosen) do
    if single_component?(parent, fragment_count), do: {:ok, chosen}, else: :fail
  end

  # The last region has to close the circuit, so it is the only one allowed to
  # join two fragments that are already connected.
  defp search([region], parent, fragment_count, chosen) do
    Enum.find_value(region.options, :fail, fn option ->
      parent = add_edges(parent, option.pairing, true)

      if single_component?(parent, fragment_count) do
        {:ok, [{region.id, option} | chosen]}
      end
    end)
  end

  defp search(regions, parent, fragment_count, chosen) do
    candidates =
      regions
      |> Enum.map(fn region ->
        options = Enum.filter(region.options, fn option -> acyclic?(parent, option.pairing) end)
        {region, options}
      end)
      |> Enum.reject(fn {_region, options} -> options == [] end)

    case candidates do
      [] ->
        :fail

      _ ->
        {region, options} =
          Enum.min_by(candidates, fn {_region, options} -> length(options) end)

        remaining = List.delete(regions, region)

        Enum.find_value(options, :fail, fn option ->
          parent = add_edges(parent, option.pairing, false)

          if forward_check?(remaining, parent) do
            case search(remaining, parent, fragment_count, [{region.id, option} | chosen]) do
              {:ok, _} = found -> found
              :fail -> nil
            end
          end
        end)
    end
  end

  # All but at most one of the regions left may still have to join fragments
  # that are already connected; that one region can be the one closing the
  # circuit.
  defp forward_check?(regions, parent) do
    regions
    |> Enum.count(fn region ->
      not Enum.any?(region.options, fn option -> acyclic?(parent, option.pairing) end)
    end)
    |> Kernel.<=(1)
  end

  defp acyclic?(parent, pairing) do
    Enum.reduce_while(pairing, parent, fn {first, second}, parent ->
      if find(parent, first) == find(parent, second) do
        {:halt, false}
      else
        {:cont, union(parent, first, second)}
      end
    end) != false
  end

  defp add_edges(parent, pairing, ignore_cycles?) do
    Enum.reduce(pairing, parent, fn {first, second}, parent ->
      if ignore_cycles? or find(parent, first) != find(parent, second) do
        union(parent, first, second)
      else
        parent
      end
    end)
  end

  defp single_component?(parent, fragment_count) do
    roots = for fragment <- 0..(fragment_count - 1), do: find(parent, fragment)
    length(Enum.uniq(roots)) == 1
  end

  # Union find over the fragments, without path compression so that the state
  # can be passed down the search unchanged.
  defp find(parent, node) do
    case Map.get(parent, node) do
      nil -> node
      ^node -> node
      parent_node -> find(parent, parent_node)
    end
  end

  defp union(parent, first, second) do
    first_root = find(parent, first)
    second_root = find(parent, second)

    if first_root == second_root do
      parent
    else
      Map.put(parent, first_root, second_root)
    end
  end

  defp fill(grid, regions, chosen) do
    regions_by_id = Map.new(regions, fn region -> {region.id, region} end)

    Enum.reduce(chosen, grid, fn {id, option}, grid ->
      region = Map.fetch!(regions_by_id, id)

      port_directions =
        Enum.group_by(region.ports, fn {cell, _, _} -> cell end, fn {_, direction, _} ->
          direction
        end)

      edge_directions = edge_directions(option.edges)

      Enum.reduce(region.cells, grid, fn cell, grid ->
        directions =
          Map.get(port_directions, cell, []) ++ Map.get(edge_directions, cell, [])

        Grid.put(grid, cell, shape_for(directions))
      end)
    end)
  end

  defp edge_directions(edges) do
    Enum.reduce(edges, %{}, fn {first, second}, directions ->
      directions
      |> Map.update(first, [direction(first, second)], &[direction(first, second) | &1])
      |> Map.update(second, [direction(second, first)], &[direction(second, first) | &1])
    end)
  end

  defp direction({x, y}, {next_x, next_y}) do
    case {next_x - x, next_y - y} do
      {1, 0} -> :right
      {-1, 0} -> :left
      {0, 1} -> :down
      {0, -1} -> :up
    end
  end

  # Connected components of a set of positions, following an adjacency map.
  defp components(positions, adjacency) do
    Enum.reduce(positions, {%{}, []}, fn position, {ids, components} ->
      if Map.has_key?(ids, position) do
        {ids, components}
      else
        cells = flood([position], MapSet.new(), adjacency)
        id = length(components)
        ids = Enum.reduce(cells, ids, fn cell, ids -> Map.put(ids, cell, id) end)
        {ids, [cells | components]}
      end
    end)
  end

  defp flood([], seen, _adjacency), do: seen

  defp flood([position | rest], seen, adjacency) do
    if MapSet.member?(seen, position) do
      flood(rest, seen, adjacency)
    else
      flood(Map.get(adjacency, position, []) ++ rest, MapSet.put(seen, position), adjacency)
    end
  end

  defp print_time(grid) do
    Enum.reduce(grid.cells, 0, fn
      {{x, y}, trace}, total when is_map_key(@base_time, trace) ->
        total + @base_time[trace] * (1 + y + 1000 * x)

      _cell, total ->
        total
    end)
  end
end
