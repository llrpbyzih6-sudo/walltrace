///|
/// Integer half-open pixel bounds: [x, x + w) × [y, y + h).
#derive(Eq, Debug, ToJson)
pub(all) struct Rect {
  x : Int32
  y : Int32
  w : Int32
  h : Int32
}

///|
/// An elementary cell, with zero-based indices into the input list.
#derive(Debug, ToJson)
pub struct Region {
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  owners : Array[Int32]
}

///|
#derive(Debug, ToJson)
pub struct Coverage {
  missing : Int64
  single : Int64
  multiple : Int64
  outside : Array[Int32]
  regions : Array[Region]
  truncated : Bool
}

///|
#derive(Debug)
pub suberror InvalidMap {
  InvalidMap(String)
}

///|
fn valid_size(n : Int32) -> Bool {
  n > 0 && n <= 1000000
}

///|
/// The limits keep endpoints in Int32 and canvas areas in Int64.
/// Samples are bounded independently of the exact pixel totals.
pub fn audit(
  width : Int32,
  height : Int32,
  panels : Array[Rect],
  limit~ : Int32 = 128,
) -> Coverage raise InvalidMap {
  guard valid_size(width) && valid_size(height) else {
    raise InvalidMap("canvas dimensions must be in 1..1000000")
  }
  guard panels.length() <= 256 && limit >= 0 && limit <= 1024 else {
    raise InvalidMap("at most 256 panels and 0..1024 samples")
  }
  let xs = [0, width]
  let outside = []
  for i, p in panels {
    guard valid_size(p.w) &&
      valid_size(p.h) &&
      p.x >= -1000000 &&
      p.x <= 1000000 &&
      p.y >= -1000000 &&
      p.y <= 1000000 else {
      raise InvalidMap("bad dimensions or origin at input \{i}")
    }
    if p.x < 0 || p.y < 0 || p.x + p.w > width || p.y + p.h > height {
      outside.push(i)
    }
    if p.x > 0 && p.x < width {
      xs.push(p.x)
    }
    if p.x + p.w > 0 && p.x + p.w < width {
      xs.push(p.x + p.w)
    }
  }
  xs.sort()
  let regions : Array[Region] = []
  let mut missing = 0L
  let mut multiple = 0L
  let mut truncated = false
  for j in 1..<xs.length() {
    let x = xs[j - 1]
    let w = xs[j] - x
    if w == 0 {
      continue
    }
    let ys = [0, height]
    let active : Array[Int32] = []
    for i, p in panels {
      if p.x <= x && x < p.x + p.w && p.y < height && p.y + p.h > 0 {
        active.push(i)
        if p.y > 0 {
          ys.push(p.y)
        }
        if p.y + p.h < height {
          ys.push(p.y + p.h)
        }
      }
    }
    ys.sort()
    // Within each open strip there is no edge in a cell's interior.
    // Thus testing its top-left pixel classifies the entire cell.
    for k in 1..<ys.length() {
      let y = ys[k - 1]
      let h = ys[k] - y
      if h == 0 {
        continue
      }
      let owners = []
      for i in active {
        let p = panels[i]
        if p.y <= y && y < p.y + p.h {
          owners.push(i)
        }
      }
      if owners.length() == 1 {
        continue
      }
      let area = w.to_int64() * h.to_int64()
      if owners.is_empty() {
        missing += area
      } else {
        multiple += area
      }
      if regions.length() < limit {
        regions.push({ x, y, w, h, owners, })
      } else {
        truncated = true
      }
    }
  }
  let single = width.to_int64() * height.to_int64() - missing - multiple
  { missing, single, multiple, regions, outside, truncated, }
}
