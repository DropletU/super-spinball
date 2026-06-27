extends StaticBody2D

class_name CollisionLine2D
@export_group("Path", "path_")
## The path that the polygon will follow. 
@export var path: Path2D
## The width of each line in the polygon. 
@export var path_width: float = 7.0

@onready var collision_polygon: CollisionPolygon2D
@onready var shape_polygon: Polygon2D
@export_group("Polygon", "polygon_")
## The color of the polygon. 
@export var polygon_color: Color = Color.WHITE


func _ready() -> void:
	if not path:
		assert(false, "'" + self.name + "'" + " does not have a Path2D set on its export member 'path'. Parent is " + get_parent().name + ".")
		return
	var path_points: PackedVector2Array
	for i in path.curve.point_count:
		path_points.append(path.curve.get_point_position(i))
	var polygon_points: PackedVector2Array
	polygon_points = get_polygon_points(path_points, path_width/2.0)
	
	if collision_polygon:
		collision_polygon.queue_free()
	collision_polygon = CollisionPolygon2D.new()
	shape_polygon = Polygon2D.new()
	collision_polygon.polygon=polygon_points
	shape_polygon.polygon=polygon_points
	shape_polygon.color=polygon_color
	self.add_child(collision_polygon)
	self.add_child(shape_polygon)
	

func get_polygon_points(path_points: PackedVector2Array, offset: float) -> PackedVector2Array:
	var right_line: PackedVector2Array = get_full_offset_line(path_points, offset)
	var left_line: PackedVector2Array = get_full_offset_line(path_points, -offset)
	var polygon: PackedVector2Array
	
	
	left_line.reverse()
	polygon=right_line+left_line
	return polygon
	

func get_full_offset_line(path_points: PackedVector2Array, offset: float) -> PackedVector2Array:
	var full_dirty_line: PackedVector2Array = []
	var full_clean_line: PackedVector2Array
	
	
	for i in path_points.size():
		if path_points.size()-1<=i:
			break
		full_dirty_line+=get_line_points(path_points[i], path_points[i+1], offset)
	
	full_clean_line = cleaned_up_lines_shape(full_dirty_line)
	
	return full_clean_line
	

func cleaned_up_lines_shape(dirty_line: PackedVector2Array) -> PackedVector2Array:
	var lines_array: Array[PackedVector2Array]
	var cleaned_up_line: PackedVector2Array
	var last_intersected:=false
	
	lines_array=get_lines_array(dirty_line)
	
	for i in lines_array.size():
		var line:=lines_array[i] 
		if not last_intersected: # Adds point if last line didn't intersect
			cleaned_up_line.append(line[0])
		
		if lines_array.size()-1==i: # Adds point if this is the last line
			cleaned_up_line.append(line[1])
			break
		
		var next_line:=lines_array[i+1]
		var intersecting_point = Geometry2D.segment_intersects_segment(line[0], 
										   line[1], next_line[0], next_line[1])
		
		if intersecting_point: # Adds intersecting point rather than end point
			cleaned_up_line.append(intersecting_point)
			last_intersected=true
		elif not line[1]==next_line[0]: # Adds end point rather than intersecting point
			cleaned_up_line.append(line[1])
			last_intersected=false
	
	return cleaned_up_line
	

func get_line_points(start_point: Vector2, end_point: Vector2, offset: float) -> PackedVector2Array:
	var line_points: PackedVector2Array
	var offset_dir: Vector2 = (end_point-start_point).normalized().orthogonal()
	offset*=-1
	line_points.append(start_point+offset_dir*offset)
	line_points.append(end_point+offset_dir*offset)
	
	return line_points
	

func get_lines_array(full_line: PackedVector2Array):
	var lines_array: Array[PackedVector2Array]
	for i in full_line.size():
		if i % 2 != 0:
			continue
		if full_line.size()-1<=i:
			break
		lines_array.append([full_line[i], full_line[i+1]])
	return lines_array
	
