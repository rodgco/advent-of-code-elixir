defmodule Advent.Year2024.Day06 do
  def part1(input) do
    map = get_plane(input)
    pos = Plane.find(map, "^")

    guard =
      %Walker{
        position: pos,
        direction: :N,
        hist: %{},
        fun: fn
          {:init, guard} ->
            guard
            |> Map.update(:hist, %{}, fn current ->
              Map.update(current, pos, 1, &(&1 + 1))
            end)

          {:walk, guard} ->
            {x, y} = next_step(guard)

            case Plane.at(map, x, y) do
              "#" ->
                %Walker{guard | direction: rotate(guard)}

              _ ->
                %{hist: hist} = guard
                hist = Map.update(hist, {x, y}, 1, &(&1 + 1))

                %Walker{guard | position: {x, y}, hist: hist}
            end

          {:end, guard} ->
            if going_out_of_bounds?(guard, map), do: {:ok, map_size(guard.hist)}, else: :nok
        end
      }

    Walker.walk(guard)
  end

  def part2(input) do
    map = get_plane(input)
    pos = Plane.find(map, "^")

    guard =
      %Walker{
        position: pos,
        direction: :N,
        hist: %{},
        store: %{
          start: pos,
          obstructions: %{}
        },
        fun: fn
          {:init, guard} ->
            guard
            |> Map.update(:hist, %{}, fn current ->
              {x, y} = guard.position
              Map.update(current, {x, y, guard.direction}, 1, &(&1 + 1))
            end)

          {:walk, guard} ->
            {x, y} = next_step(guard)

            case Plane.at(map, x, y) do
              "#" ->
                %{guard | direction: rotate(guard)}

              _ ->
                %{hist: hist, store: store} = guard
                %{start: start, obstructions: obstructions} = store

                hist = Map.update(hist, {x, y, guard.direction}, 1, &(&1 + 1))

                is_new_loop? =
                  if {x, y} != start && !Map.get(obstructions, {x, y}) do
                    faux_walker(guard, map)
                  else
                    false
                  end

                obstructions =
                  if is_new_loop? do
                    Map.update(obstructions, {x, y}, 1, &(&1 + 1))
                  else
                    obstructions
                  end

                %{
                  guard
                  | position: {x, y},
                    hist: hist,
                    store: %{store | obstructions: obstructions}
                }
            end

          {:end, guard} ->
            if going_out_of_bounds?(guard, map),
              do: {:ok, map_size(guard.store.obstructions)},
              else: :nok
        end
      }

    Walker.walk(guard)
  end

  defp faux_walker(guard, map) do
    %{hist: hist, position: pos} = guard
    dir = rotate(guard)

    faux_guard = %Walker{
      position: pos,
      direction: dir,
      hist: %{},
      fun: fn
        {:init, faux_guard} ->
          faux_guard
          |> Map.update(:hist, %{}, fn current ->
            {x, y} = faux_guard.position
            Map.update(current, {x, y, faux_guard.direction}, 1, &(&1 + 1))
          end)

        {:walk, faux_guard} ->
          {x, y} = next_step(faux_guard)

          case Plane.at(map, x, y) do
            "#" ->
              %{faux_guard | direction: rotate(faux_guard)}

            _ ->
              %{hist: faux_hist} = faux_guard
              faux_hist = Map.update(faux_hist, {x, y, faux_guard.direction}, 1, &(&1 + 1))

              %{faux_guard | position: {x, y}, hist: faux_hist}
          end

        {:end, faux_guard} ->
          %{position: {x, y}, direction: d, hist: faux_hist} = faux_guard

          cond do
            # Find a position where the guard has been befor on the same direaction. 
            # The guard will repeat a path done before, and reach the new block.            
            Map.get(hist, {x, y, d}, false) ->
              {:ok, true}

            # Guard has run out of bounds, stop 
            going_out_of_bounds?(faux_guard, map) ->
              {:ok, false}

            # Got in a loop outside of the path.
            Enum.count(Map.filter(faux_hist, fn {_k, val} -> val > 1 end)) > 0 ->
              {:ok, false}

            true ->
              :nok
          end
      end
    }

    Walker.walk(faux_guard)
  end

  defp rotate(%{direction: direction}) do
    case direction do
      :N -> :E
      :E -> :S
      :S -> :W
      :W -> :N
    end
  end

  defp next_step(%{position: {x, y}, direction: direction}) do
    case direction do
      :N -> {x, y - 1}
      :E -> {x + 1, y}
      :S -> {x, y + 1}
      :W -> {x - 1, y}
    end
  end

  def going_out_of_bounds?(%{direction: d, position: {x, y}}, %{width: w, height: h}) do
    cond do
      {:N, 0} === {d, y} -> true
      {:E, h - 1} === {d, x} -> true
      {:S, w - 1} === {d, y} -> true
      {:W, 0} === {d, x} -> true
      true -> false
    end
  end

  defp get_plane(input) do
    input
    |> Input.to_tuples(fn line ->
      String.codepoints(line)
      |> List.to_tuple()
    end)
    |> Plane.new()
  end
end
