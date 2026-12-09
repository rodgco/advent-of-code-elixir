defmodule Advent.Year2023.Day15 do
  @doc """
  Sum of the hashes of every step.
  """
  def part1(input) do
    input
    |> steps()
    |> Enum.map(&hash/1)
    |> Enum.sum()
  end

  defp hash(text) do
    text
    |> String.to_charlist()
    |> Enum.reduce(0, fn char, value -> rem((value + char) * 17, 256) end)
  end

  defp steps(input), do: input |> String.trim() |> String.split(",", trim: true)

  @doc """
  Focusing power of the lens boxes after running all the steps.
  """
  def part2(input) do
    boxes =
      input
      |> steps()
      |> Enum.reduce(%{}, fn step, boxes -> run(step, boxes) end)

    boxes
    |> Enum.flat_map(fn {box, lenses} ->
      lenses
      |> Enum.with_index(1)
      |> Enum.map(fn {{_label, focal}, slot} -> (box + 1) * slot * focal end)
    end)
    |> Enum.sum()
  end

  defp run(step, boxes) do
    if String.ends_with?(step, "-") do
      label = String.replace_suffix(step, "-", "")

      Map.update(boxes, hash(label), [], fn lenses ->
        Enum.reject(lenses, fn {name, _focal} -> name == label end)
      end)
    else
      [label, focal] = String.split(step, "=")
      focal = String.to_integer(focal)

      Map.update(boxes, hash(label), [{label, focal}], fn lenses ->
        if Enum.any?(lenses, fn {name, _focal} -> name == label end) do
          Enum.map(lenses, fn
            {name, _value} when name == label -> {label, focal}
            lens -> lens
          end)
        else
          lenses ++ [{label, focal}]
        end
      end)
    end
  end
end
