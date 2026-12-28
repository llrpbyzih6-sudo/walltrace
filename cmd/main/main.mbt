///|
fn main {
  let tiles : Array[@wall.Tile] = [
    { source_x: 960, source_y: 0, output: { x: 0, y: 0, w: 960, h: 1080, }, },
    { source_x: 0, source_y: 0, output: { x: 960, y: 0, w: 960, h: 1080, }, },
  ]
  let report = @wall.inspect_wall(1920, 1080, tiles) catch {
    _ => {
      println("Invalid example")
      return
    }
  }
  println(ToJson::to_json(report).stringify())
}
