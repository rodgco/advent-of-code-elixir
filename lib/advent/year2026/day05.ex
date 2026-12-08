defmodule Advent.Year2026.Day05 do
  @doc """
  Sums every value reachable with at most three button presses.
  """
  def part1(input) do
    input
    |> parse_buttons()
    |> reachable(3)
    |> Enum.sum()
  end

  def part2(input) do
    input
  end

  defp reachable(buttons, presses) do
    Enum.reduce(1..presses, MapSet.new([0]), fn _press, reachable ->
      for value <- reachable, button <- buttons, into: reachable do
        press(button, value)
      end
    end)
  end

  defp press({:append, digit}, value) when value == 0, do: digit
  defp press({:append, digit}, value), do: value * 10 + digit
  defp press({:multiply, factor}, value), do: value * factor
  defp press({:divide, divisor}, value), do: div(value, divisor)
  defp press({:backspace}, value), do: div(value, 10)
  defp press({:octal}, value), do: value |> Integer.to_string(8) |> String.to_integer()

  defp press({:replace, from, to}, value) do
    value
    |> Integer.to_string()
    |> String.replace(Integer.to_string(from), Integer.to_string(to))
    |> String.to_integer()
  end

  defp parse_buttons(input) do
    ~r/\[([^\]]+)\]/
    |> Regex.scan(input, capture: :all_but_first)
    |> Enum.map(fn [token] -> parse_button(token) end)
  end

  defp parse_button("oct"), do: {:octal}
  defp parse_button("bksp"), do: {:backspace}

  defp parse_button(<<"*", factor::binary>>), do: {:multiply, String.to_integer(factor)}
  defp parse_button(<<"/", divisor::binary>>), do: {:divide, String.to_integer(divisor)}

  defp parse_button(token) do
    case String.split(token, "->") do
      [from, to] -> {:replace, String.to_integer(from), String.to_integer(to)}
      [digit] -> {:append, String.to_integer(digit)}
    end
  end
end
