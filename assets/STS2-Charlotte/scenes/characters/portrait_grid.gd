extends Polygon2D

# Regular UVs follow the original illustration; only the instance's vertices move.
var source := PackedVector2Array()

func make_grid(columns: int, rows: int) -> void:
	var size_px := texture.get_size()
	var faces: Array[PackedInt32Array] = []
	for j in rows + 1:
		for i in columns + 1:
			source.append(Vector2(i * size_px.x / columns, j * size_px.y / rows))
			if i < columns and j < rows:
				var k := j * (columns + 1) + i
				faces.append(PackedInt32Array([k, k + 1, k + columns + 2]))
				faces.append(PackedInt32Array([k, k + columns + 2, k + columns + 1]))
	polygon = source
	uv = source
	polygons = faces
