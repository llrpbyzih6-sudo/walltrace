///|
test "bad rows do not produce a report" {
  for
    raw in [
      "[1,1,[[0,0,0,0,1]]]", "invalid", "[42,0,[]]", "[2,2,[[0,0,0,0,-1,2]]]", "[1.5,2,[]]",
      "[2147483649,2,[]]",
    ] {
    assert_eq(@bridge.probe(raw), "null")
  }
}

///|
test "bridge accepts zero origin" {
  assert_true(@bridge.probe("[2,1,[[0,0,0,0,2,1]]]") != "null")
}
