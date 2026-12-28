///|
test "reject invalid geometry before doing endpoint arithmetic" {
  for
    p in [
      @walltrace.Rect::{ x: 0, y: 0, w: 0, h: 4, },
      { x: 2147483647, y: 0, w: 1, h: 1, },
      { x: 0, y: 0, w: 1, h: -1, },
      { x: 0, y: 0, w: 1000001, h: 1, },
    ] {
    assert_true((Some(@walltrace.audit(4, 4, [p])) catch { _ => None }) is None)
  }
  assert_true(
    (Some(@walltrace.audit(2, 2, [], limit=1025)) catch { _ => None }) is None,
  )
  let a : @walltrace.Rect = { x: 0, y: 0, w: 1, h: 1, }
  assert_true(
    (Some(@walltrace.audit(2, 2, Array::make(257, a))) catch { _ => None })
    is None,
  )
}

///|
test "witness limit does not truncate counts" {
  let r = @walltrace.audit(
    50,
    30,
    [{ x: 45, y: 0, w: 9, h: 8, }, { x: 60, y: 5, w: 2, h: 2, }],
    limit=0,
  )
  assert_eq(r.outside, [0, 1])
  assert_eq(r.single, 40L)
  assert_eq(r.missing, 1460L)
  assert_true(r.truncated)
  assert_eq(r.regions.length(), 0)
}

///|
test "exhaustive 2x2 tiling pairs against an independent per-pixel oracle" {
  let choices : Array[@walltrace.Rect] = []
  for x in -1..<3 {
    for y in -1..<3 {
      for w in 1..<4 {
        for h in 1..<4 {
          choices.push({ x, y, w, h, })
        }
      }
    }
  }
  for a in choices {
    for b in choices {
      let tiles = [a, b]
      let result = @walltrace.audit(2, 2, tiles)
      let mut missing = 0L
      let mut overlap = 0L
      let mut single = 0L
      for x in 0..<2 {
        for y in 0..<2 {
          let expected : Array[Int32] = []
          for i, p in tiles {
            if x >= p.x && x - p.x < p.w && y >= p.y && y - p.y < p.h {
              expected.push(i)
            }
          }
          match expected.length() {
            0 => missing += 1L
            1 => single += 1L
            _ => overlap += 1L
          }
          let mut count = 0
          for z in result.regions {
            if x >= z.x && x - z.x < z.w && y >= z.y && y - z.y < z.h {
              count += 1
              assert_eq(z.owners, expected)
            }
          }
          assert_eq(count, if expected.length() == 1 { 0 } else { 1 })
        }
      }
      assert_eq(result.missing, missing)
      assert_eq(result.multiple, overlap)
      assert_eq(result.single, single)
    }
  }
}
