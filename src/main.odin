package tilemap

import "core:fmt"
import rl "vendor:raylib"
import sprite "../../mushrooms-and-alchemy/src/components/sprite/"

Vec2 :: rl.Vector2
Rec2 :: rl.Rectangle

TileMap :: struct {
	tMap: sprite.StaticSprite,
	tiles: []i32,
	rows, cols, size: i32,
	offset: Vec2,
}

new_tile_map :: proc(
	img: rl.Texture2D, srcSize, srcRows, srcCols: i32, tileMap: []i32, size, rows, cols: i32, offset: Vec2
) -> TileMap {
	assert(rows*cols == i32(len(tileMap)), "mismatched size of the tilemap")

	t : TileMap
	tiles : [dynamic]Rec2
	defer delete(tiles)

	for y : i32 = 0; y < srcRows; y += 1 {
		for x : i32 = 0; x < srcCols; x += 1 {
			// fmt.printf("x: {} y: {}\n", x, y)
			append(&tiles, Rec2{f32(x * srcSize), f32(y * srcSize), f32(srcSize), f32(srcSize)})
		}
	}

	// fmt.printf("Len: {}\n", len(tiles[:]))
	t.tMap = sprite.new_static_sprite(img)
	for tile, idx in tiles {
		sprite.add_sub_image(&t.tMap, i32(idx), tile)
	}

	// fmt.printf("{}\n", tiles)


	t.tiles = tileMap
	t.size = size
	t.cols = cols
	t.rows = rows
	t.offset = offset


	return t
}

testTiles : []i32 = {
	11, 33,
	33, 11,
}

draw_tiles :: proc(tMap: ^TileMap) {
	for tile, idx in tMap.tiles {
		position: rl.Vector2
		position.x = f32((i32(idx) % tMap.cols) * tMap.size) + tMap.offset.x
		position.y = f32((i32(idx) / tMap.cols) * tMap.size) + tMap.offset.y


		sprite.draw_static_sprite(&tMap.tMap, position, tile, autoDefault = false)
	}
}

main :: proc() {
	rl.InitWindow(1280, 720, "Tile Map Loading")
	rl.ClearWindowState({.WINDOW_RESIZABLE})
	rl.SetExitKey(.Q)
	rl.SetTargetFPS(480)

	tMap := new_tile_map(rl.LoadTexture("sheet.png"), 16, 8, 17,testTiles, 16, 2, 2, {0, 0}, )

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.SKYBLUE)
		rl.DrawFPS(0, 0)
		draw_tiles(&tMap)

		// sprite.draw_static_sprite(&tMap.tMap, {0, 0})

		for _, idx in tMap.tiles {
			// fmt.printf("Len: {}\n", idx)
			position: Rec2
			position.x = f32((i32(idx) % tMap.cols) * tMap.size) + tMap.offset.x
			position.y = f32((i32(idx) / tMap.cols) * tMap.size) + tMap.offset.y
			position.width = 16
			position.height = 16

			rl.DrawRectangleLinesEx(position, 1, rl.RED)

		}

		rl.EndDrawing()

	}
}
