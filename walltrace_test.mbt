///|
test "touching panels partition the display" {
  let r = @walltrace.audit(1920, 1080, [
    { x: 0, y: 0, w: 960, h: 1080, },
    { x: 960, y: 0, w: 960, h: 1080, },
  ])
  assert_eq(r.missing, 0L)
  assert_eq(r.multiple, 0L)
  assert_eq(r.single, 2073600L)
}

///|
test "a left shift hides a gap behind an equal overlap" {
  let r = @walltrace.audit(1920, 1080, [
    { x: 0, y: 0, w: 960, h: 1080, },
    { x: 959, y: 0, w: 960, h: 1080, },
  ])
  assert_eq(r.missing, 1080L)
  assert_eq(r.multiple, 1080L)
  assert_eq(r.regions[0].x, 959)
  assert_eq(r.regions[0].owners, [0, 1])
  assert_eq(r.regions[1].x, 1919)
  assert_eq(r.regions[1].owners, [])
}

///|
test "three-way overlap counts each pixel once" {
  let block : @walltrace.Rect = { x: 0, y: 0, w: 4, h: 3, }
  let r = @walltrace.audit(4, 3, [block, block, block])
  assert_eq(r.multiple, 12L)
  assert_eq(r.regions[0].owners, [0, 1, 2])
}

///|
test "large empty canvas uses 64-bit area" {
  let r = @walltrace.audit(1000000, 1000000, [])
  assert_eq(r.missing, 1000000000000L)
  assert_eq(r.regions.length(), 1)
}
