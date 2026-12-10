defmodule AocKit.NumberTest do
  use ExUnit.Case, async: true
  doctest AocKit.Number

  alias AocKit.Number

  test "lcm and lcm_of" do
    assert Number.lcm(4, 6) == 12
    assert Number.lcm(3, 5) == 15
    assert Number.lcm_of([3, 4, 6]) == 12
    assert Number.lcm_of([]) == 1
    assert Number.lcm_of([19667, 14681]) == Number.lcm(19667, 14681)
  end

  test "gcd" do
    assert Number.gcd(12, 18) == 6
    assert Number.gcd(7, 13) == 1
  end

  test "popcount" do
    assert Number.popcount(0) == 0
    assert Number.popcount(1) == 1
    assert Number.popcount(0b1011) == 3
    assert Number.popcount(2 ** 200) == 1
  end

  test "bits" do
    assert Number.bits(0) == [0]
    assert Number.bits(11) == [1, 0, 1, 1]
    assert Number.bits(3, 4) == [0, 0, 1, 1]
    assert Number.bits(7, 2) == [1, 1]
    # 2023 day 5 / 2024 day 7 style bit masks
    assert Number.bits(5, 3) |> Enum.map(&(&1 == 1)) == [true, false, true]
  end

  test "bases" do
    assert Number.from_base("ff", 16) == 255
    assert Number.from_base("345300", 8) == 117_440
    assert Number.to_base(255, 16) == "FF"
    assert Number.to_base(117_440, 8) == "345300"
  end

  test "digits, digit_count and concat" do
    assert Number.digits(1234) == [1, 2, 3, 4]
    assert Number.digit_count(0) == 1
    assert Number.digit_count(2024) == 4
    assert Number.concat(12, 345) == 12345
    assert Number.concat(6, 15) == 615
  end
end
