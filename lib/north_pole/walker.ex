defmodule Walker do
  defstruct position: {0, 0}, direction: :N, hist: %{}, fun: nil, store: %{}

  def walk(walker) do
    walker.fun.({:init, walker})
    |> do_walk()
  end

  defp do_walk(walker) do
    case walker.fun.({:end, walker}) do
      {:ok, value} ->
        value

      :nok ->
        do_walk(walker.fun.({:walk, walker}))
    end
  end
end
