package tilemap

import "core:fmt"
import rl "vendor:raylib"

testTiles : []i32 = {
	0, 1, 0, 1, 0,
	1, 0, 1, 0, 1,
	0, 1, 0, 1, 0,
	1, 0, 1, 0, 1,
	0, 1, 0, 1, 0,
}

TILE_COLS : i32 : 5
TILE_ROWS : i32 : 5
TILE_SIZE : i32 : 32

draw_tile :: proc(type: i32, idx: i32, offset: rl.Vector2, colour: rl.Color) {
	position: rl.Vector2
	position.x = f32((idx % TILE_ROWS) * TILE_SIZE) 
	position.y = f32((idx / TILE_ROWS) * TILE_SIZE)

	rl.DrawRectanglePro({position.x, position.y, f32(TILE_SIZE), f32(TILE_SIZE)}, offset*-1, 0, colour)
}

draw_tiles :: proc(tiles: []i32, offset: rl.Vector2) {
	for tile, idx in tiles {
		colour := idx % 2 == 0 ? rl.RED : rl.BLACK
		draw_tile(tile, i32(idx), {100, 100}, colour)
	}
}

main :: proc() {
	rl.InitWindow(1280, 720, "Tile Map Loading")
	rl.ClearWindowState({.WINDOW_RESIZABLE})
	rl.SetExitKey(.Q)
	rl.SetTargetFPS(480)

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.SKYBLUE)
		rl.DrawFPS(0, 0)
		draw_tiles(testTiles, {100, 100} )

		rl.EndDrawing()

	}
}
