package tilemap

import "core:fmt"
import rl "vendor:raylib"
import sprite "../../mushrooms-and-alchemy/src/components/sprite"

Vec2 :: rl.Vector2
Rec2 :: rl.Rectangle

Grid :: struct {
	size: Vec2,
	cols, rows: i32
}

new_grid :: proc {
	new_grid_rect,
	new_grid_square,
}

@(private)
new_grid_square :: proc(size: Vec2, cols, rows: i32) -> Grid {
	return {
		size = size,
		rows = rows,
		cols = cols,
	}
}

@(private)
new_grid_rect :: proc(size, cols, rows: i32) -> Grid {
	return {
		size = {f32(size), f32(size)},
		rows = rows,
		cols = cols,
	}
}

TileMap :: struct {
	tMap: sprite.StaticSprite,
	tiles: []i32,
	rows, cols: i32,
	offset, size: Vec2,
}

new_tile_map :: proc(
	img: rl.Texture2D, srcImg: Grid, tileMap: []i32, mapData: Grid, offset: Vec2 = {0, 0}
) -> TileMap {
	assert(mapData.rows*mapData.cols == i32(len(tileMap)), "mismatched size of the tilemap")

	t : TileMap
	tiles : [dynamic]Rec2
	defer delete(tiles)

	for y : i32 = 0; y < srcImg.rows; y += 1 {
		for x : i32 = 0; x < srcImg.cols; x += 1 {
			// fmt.printf("x: {} y: {}\n", x, y)
			srcRect := Rec2{
				f32(x) * srcImg.size.x, f32(y) * srcImg.size.y, srcImg.size.x, srcImg.size.y
			}
			append(&tiles, srcRect)
			// fmt.printf("Src Rec: {}\n", srcRect)
		}
	}

	// fmt.printf("Len: {}\n", len(tiles[:]))
	t.tMap = sprite.new_static_sprite(img)
	for tile, idx in tiles {
		fmt.printf("Adding tile num {}: {}\n", idx, tile)
		sprite.add_sub_image(&t.tMap, i32(idx), tile)
	}

	for tType, _ in tileMap {
		assert(tType >= 0 && int(tType) < len(tiles), "Too large of a number used in tilemap")
	}

	t.tiles = tileMap
	t.size = mapData.size
	t.cols = mapData.cols
	t.rows = mapData.rows
	t.offset = offset


	return t
}

testTiles : []i32 = {
	10, 11, 12,
	25, 08, 26,
}

draw_tiles :: proc(tMap: ^TileMap) {
	for tile, idx in tMap.tiles {
		position: rl.Vector2
		position.x = f32((i32(idx) % tMap.cols)) * tMap.size.x + tMap.offset.x //- 4
		position.y = f32((i32(idx) / tMap.cols)) * tMap.size.y + tMap.offset.y //- 4


		sprite.draw_static_sprite(
			&tMap.tMap, position, i32(tile), autoDefault = false, scale = 4
		)
	}
}

main :: proc() {
	rl.InitWindow(1280, 720, "Tile Map Loading")
	rl.ClearWindowState({.WINDOW_RESIZABLE})
	rl.SetExitKey(.Q)
	rl.SetTargetFPS(480)

	sheet := rl.LoadTexture("sheet.png")
	defer rl.UnloadTexture(sheet)
	rl.SetTextureFilter(sheet, .POINT)
	tMap := new_tile_map(
		sheet, new_grid(16, 17, 8), testTiles, new_grid(64, 3, 2), 	
	)

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.SKYBLUE)
		rl.DrawFPS(0, 0)
		draw_tiles(&tMap)

		rl.EndDrawing()
	}
}

