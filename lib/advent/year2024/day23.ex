defmodule Advent.Year2024.Day23 do
  alias AocKit.Parse

  @doc """
  Triangles that include at least one computer whose name starts with `t`.
  """
  def part1(input) do
    graph = parse_input(input)

    triangles =
      for {a, neighbours} <- graph,
          b <- neighbours,
          a < b,
          c <- neighbours,
          b < c,
          MapSet.member?(Map.fetch!(graph, b), c),
          String.starts_with?(a, "t") or String.starts_with?(b, "t") or
            String.starts_with?(c, "t"),
          do: {a, b, c}

    length(triangles)
  end

  @doc """
  The password of the biggest group of fully connected computers.
  """
  def part2(input) do
    graph = parse_input(input)

    graph
    |> Map.keys()
    |> largest_clique(graph, MapSet.new())
    |> Enum.sort()
    |> Enum.join(",")
  end

  # Bron-Kerbosch with pivoting.
  defp largest_clique([], _graph, clique), do: clique

  defp largest_clique(candidates, graph, clique) do
    {best, _candidates} =
      Enum.reduce(candidates, {clique, candidates}, fn computer, {best, candidates} ->
        candidates = Enum.reject(candidates, &(&1 == computer))

        grown =
          candidates
          |> Enum.filter(&MapSet.member?(Map.fetch!(graph, computer), &1))
          |> largest_clique(graph, MapSet.put(clique, computer))

        {if(MapSet.size(grown) > MapSet.size(best), do: grown, else: best), candidates}
      end)

    best
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.reduce(%{}, fn line, graph ->
      [a, b] = String.split(line, "-")

      graph
      |> Map.update(a, MapSet.new([b]), &MapSet.put(&1, b))
      |> Map.update(b, MapSet.new([a]), &MapSet.put(&1, a))
    end)
  end
end
