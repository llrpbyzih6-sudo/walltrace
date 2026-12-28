///|
test "swapping cables preserves both covers but changes the source" {
  let r = @walltrace.inspect_wall(1920, 1080, [
    { source_x: 960, source_y: 0, output: { x: 0, y: 0, w: 960, h: 1080, }, },
    { source_x: 0, source_y: 0, output: { x: 960, y: 0, w: 960, h: 1080, }, },
  ])
  assert_eq(r.source.single, 2073600L)
  assert_eq(r.wall.single, 2073600L)
  assert_eq(r.shifted.length(), 2)
  assert_eq(r.shifted[0].dx, 960)
  assert_eq(r.shifted[1].dx, -960)
}

///|
test "source reused, display placement alone appears perfect" {
  let r = @walltrace.inspect_wall(20, 10, [
    { source_x: 0, source_y: 0, output: { x: 0, y: 0, w: 10, h: 10, }, },
    { source_x: 0, source_y: 0, output: { x: 10, y: 0, w: 10, h: 10, }, },
  ])
  assert_eq(r.wall.single, 200L)
  assert_eq(r.source.multiple, 100L)
  assert_eq(r.source.missing, 100L)
  assert_eq(r.shifted[0].tile, 1)
}

///|
test "negative origin clips coverage and reports original tile shift" {
  let r = @walltrace.inspect_wall(3, 4, [
    { source_x: 0, source_y: 0, output: { x: -1, y: 0, w: 3, h: 4, }, },
  ])
  assert_eq(r.wall.outside, [0])
  assert_eq(r.wall.single, 8L)
  assert_eq(r.wall.missing, 4L)
  assert_eq(r.source.single, 12L)
  assert_eq(r.shifted[0].dx, 1)
}
