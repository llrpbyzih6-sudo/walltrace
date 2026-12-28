///|
/// Destination and source have the same size and orientation.
pub(all) struct Tile {
  source_x : Int32
  source_y : Int32
  output : Rect
}

///|
#derive(Debug, ToJson)
pub struct Offset {
  tile : Int32
  dx : Int32
  dy : Int32
}

///|
#derive(Debug, ToJson)
pub struct Inspection {
  source : Coverage
  wall : Coverage
  shifted : Array[Offset]
}

///|
/// Strict one-to-one display mode. Deliberate crops and mirrors are out of scope.
pub fn inspect_wall(
  width : Int32,
  height : Int32,
  tiles : Array[Tile],
) -> Inspection raise InvalidMap {
  guard tiles.length() <= 256 else { raise InvalidMap("too many tiles") }
  let from = []
  let dest = []
  for t in tiles {
    let o = t.output
    from.push(Rect::{ x: t.source_x, y: t.source_y, w: o.w, h: o.h, })
    dest.push(o)
  }
  let source = audit(width, height, from)
  let wall = audit(width, height, dest)
  let shifted = []
  for i, t in tiles {
    let dx = t.source_x - t.output.x
    let dy = t.source_y - t.output.y
    if dx != 0 || dy != 0 {
      shifted.push(Offset::{ tile: i, dx, dy, })
    }
  }
  { source, wall, shifted, }
}
