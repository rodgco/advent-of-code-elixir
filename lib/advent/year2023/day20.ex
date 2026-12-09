defmodule Advent.Year2023.Day20 do
  @doc """
  Product of the low and high pulses sent in a thousand button presses.
  """
  def part1(input) do
    machine = parse_input(input)

    1..1000//1
    |> Enum.reduce(%{machine | lows: 0, highs: 0}, fn _, state -> press(state) end)
    |> then(fn state -> state.lows * state.highs end)
  end

  defp press(state) do
    state
    |> Map.update!(:press, &(&1 + 1))
    |> deliver([{"button", "broadcaster", 0}])
  end

  defp deliver(state, []), do: state

  defp deliver(state, [{from, to, level} | pulses]) do
    state = watch_high(state, from, to, level)

    state =
      state
      |> Map.update!(:lows, &(&1 + if(level == 0, do: 1, else: 0)))
      |> Map.update!(:highs, &(&1 + if(level == 1, do: 1, else: 0)))

    case Map.get(state.modules, to) do
      nil ->
        deliver(state, pulses)

      %{type: :flipflop} = module ->
        if level == 1 do
          deliver(state, pulses)
        else
          on? = not Map.get(state.flipflops, to, false)

          state =
            state
            |> Map.update!(:flipflops, &Map.put(&1, to, on?))
            |> Map.update!(:sends, &record(&1, to, on?))

          outgoing =
            Enum.map(module.destinations, fn destination ->
              {to, destination, if(on?, do: 1, else: 0)}
            end)

          deliver(state, pulses ++ outgoing)
        end

      %{type: :conjunction} = module ->
        memory = Map.put(Map.fetch!(state.memory, to), from, level)
        all_high? = Enum.all?(memory, fn {_input, value} -> value == 1 end)

        state =
          state
          |> Map.update!(:memory, &Map.put(&1, to, memory))
          |> Map.update!(:sends, &record(&1, to, all_high? and level == 0))

        outgoing =
          Enum.map(module.destinations, fn destination ->
            {to, destination, if(all_high?, do: 0, else: 1)}
          end)

        deliver(state, pulses ++ outgoing)

      %{type: :broadcaster} = module ->
        outgoing = Enum.map(module.destinations, fn destination -> {to, destination, level} end)
        deliver(state, pulses ++ outgoing)
    end
  end

  defp watch_high(%{watch: watch} = state, from, to, 1) when watch != nil do
    if to == watch do
      Map.update!(state, :first_high, fn first -> Map.put_new(first, from, state.press) end)
    else
      state
    end
  end

  defp watch_high(state, _from, _to, _level), do: state

  defp record(sends, _name, false), do: sends
  defp record(sends, name, true), do: Map.update(sends, name, 1, &(&1 + 1))

  @doc false
  def parse_input(input) do
    edges =
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [module, destination_list] = String.split(line, " -> ")
        name = module |> String.trim_leading("%") |> String.trim_leading("&")
        destinations = String.split(destination_list, ", ")

        type =
          cond do
            String.starts_with?(module, "%") -> :flipflop
            String.starts_with?(module, "&") -> :conjunction
            true -> :broadcaster
          end

        {name, type, destinations}
      end)

    modules =
      Map.new(edges, fn {name, type, destinations} ->
        {name, %{type: type, destinations: destinations}}
      end)

    inputs =
      Enum.reduce(edges, %{}, fn {name, _type, destinations}, inputs ->
        Enum.reduce(destinations, inputs, fn destination, inputs ->
          Map.update(inputs, destination, [name], &[name | &1])
        end)
      end)

    memory =
      modules
      |> Enum.filter(fn {_name, module} -> module.type == :conjunction end)
      |> Map.new(fn {name, _module} ->
        {name, Map.new(Map.get(inputs, name, []), &{&1, 0})}
      end)

    %{
      modules: modules,
      inputs: inputs,
      memory: memory,
      flipflops: %{},
      sends: %{},
      lows: 0,
      highs: 0,
      press: 0,
      watch: nil,
      first_high: %{}
    }
  end

  @doc """
  Number of button presses until `rx` receives a low pulse, from the cycles of
  the four modules that feed it.
  """
  def part2(input) do
    machine = parse_input(input)

    feeder =
      Enum.find_value(machine.inputs, fn {destination, sources} ->
        if destination == "rx", do: hd(sources)
      end)

    inputs = machine.inputs |> Map.fetch!(feeder) |> MapSet.new()
    machine = %{machine | watch: feeder}

    cycle = fn cycle, state ->
      if MapSet.subset?(inputs, MapSet.new(Map.keys(state.first_high))) do
        state.first_high
      else
        cycle.(cycle, press(state))
      end
    end

    cycle.(cycle, machine)
    |> Map.values()
    |> Enum.reduce(&least_common_multiple/2)
  end

  defp least_common_multiple(first, second), do: div(first, Integer.gcd(first, second)) * second
end
