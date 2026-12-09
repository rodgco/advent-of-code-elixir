defmodule Advent.Year2023.Day25Test do
  use ExUnit.Case
  import Elixir.Advent.Year2023.Day25
  @moduletag :"y2023.d25"
  @moduletag :y2023

  @example """
  jqt: rhn xhk nvd
  rsh: frs pzl lsr
  xhk: hfx
  cmg: qnr nvd lhk bvb
  rhn: xhk bvb hfx
  bvb: xhk hfx
  pzl: lsr hfx nvd
  qnr: nvd
  ntq: jqt hfx bvb xhk
  nvd: lhk
  lsr: lhk
  rzs: qnr cmg lsr rsh
  frs: qnr lhk lsr
  """

  @tag :"y2023.d25.p1"
  test "part1" do
    assert 54 === part1(@example)
  end
end
