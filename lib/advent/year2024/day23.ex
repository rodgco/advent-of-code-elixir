defmodule Advent.Year2024.Day23 do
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

  def part2(input) do
    input
  end

  @doc false
  def parse_input(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, graph ->
      [a, b] = String.split(line, "-")

      graph
      |> Map.update(a, MapSet.new([b]), &MapSet.put(&1, b))
      |> Map.update(b, MapSet.new([a]), &MapSet.put(&1, a))
    end)
  end
end
