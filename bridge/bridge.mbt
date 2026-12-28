///|
/// Input is [width,height,[[sourceX,sourceY,x,y,width,height],...]].
/// Return null on malformed input, never a plausible-looking partial report.
#export_name("probe")
pub fn probe(raw : String) -> String {
  if raw.length() > 65536 {
    return "null"
  }
  try {
    let arg : (Int32, Int32, Array[Array[Int32]]) = @json.from_json(
      @json.parse(raw),
    )
    let (w, h, rows) = arg
    guard rows.length() <= 256 else { return "null" }
    let tiles : Array[@wall.Tile] = []
    for row in rows {
      guard row.length() == 6 else { return "null" }
      tiles.push({
        source_x: row[0],
        source_y: row[1],
        output: { x: row[2], y: row[3], w: row[4], h: row[5], },
      })
    }
    ToJson::to_json(@wall.inspect_wall(w, h, tiles)).stringify()
  } catch {
    _ => "null"
  }
}
