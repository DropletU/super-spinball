extends Path2D

class_name PinballPath2D

@export var physics_material_override: PhysicsMaterial

@onready var right_line: = CollisionLine2D.new()
@onready var left_line: = CollisionLine2D.new()

@export var path_width:=25.0
@export var line_sizes:=7.0
@export_group("Color", "color_")
@export var color_lines: = Color.WHITE
@export var color_background: = Color.GRAY

@export_group("Custom Points", "custom_")
@export var custom_fill_start:=false
@export var custom_right_start: Marker2D
@export var custom_left_start: Marker2D
@export var custom_fill_end:=false
@export var custom_right_end: Marker2D
@export var custom_left_end: Marker2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not curve.get_point_position(1):
		push_error("Not enough points for the Curve2D inside of ", name, ".")
		return
	
	var path_points: PackedVector2Array
	for i in curve.point_count:
		path_points.append(curve.get_point_position(i))
	
	var right_path: Path2D = get_full_offset_line(path_points, path_width/2.0, "right")
	var left_path: Path2D = get_full_offset_line(path_points, -path_width/2.0, "left")
	var right_points: = right_path.curve.point_count
	var left_points: = left_path.curve.point_count
	
	
	var background_polygon_points: PackedVector2Array
	var background_polygon: = Polygon2D.new()
	
	for i in right_points:
		background_polygon_points.append(right_path.curve.get_point_position(i))
	for i in left_points:
		background_polygon_points.append(left_path.curve.get_point_position(left_points-1-i))
	
	if not custom_fill_start:
		if custom_right_start:
			right_path.curve.add_point(custom_right_start.position, Vector2.ZERO, Vector2.ZERO, 0)
		if custom_left_start:
			left_path.curve.add_point(custom_left_start.position, Vector2.ZERO, Vector2.ZERO, 0)
	if not custom_fill_end:
		if custom_right_end:
			right_path.curve.add_point(custom_right_end.position)
		if custom_left_end:
			left_path.curve.add_point(custom_left_end.position)
	
	
	right_line.path = right_path
	right_line.path_width = line_sizes
	right_line.polygon_color = color_lines
	right_line.physics_material_override=physics_material_override
	
	left_line.path = left_path
	left_line.path_width = line_sizes
	left_line.polygon_color = color_lines
	left_line.physics_material_override=physics_material_override
	
	background_polygon.polygon = background_polygon_points
	background_polygon.color = color_background
	
	add_child(background_polygon)
	add_child(right_line)
	add_child(left_line)
	

func get_full_offset_line(path_points: PackedVector2Array, offset: float, side_hint:="") -> Path2D:
	var full_dirty_line: PackedVector2Array = []
	var full_clean_line: Path2D
	
	
	for i in path_points.size():
		if path_points.size()-1<=i:
			break
		full_dirty_line+=get_line_points(path_points[i], path_points[i+1], offset)
	
	full_clean_line = cleaned_up_lines_shape(full_dirty_line, side_hint)
	
	
	return full_clean_line
	

func cleaned_up_lines_shape(dirty_line: PackedVector2Array, side_hint:="") -> Path2D:
	var lines_array: Array[PackedVector2Array]
	var cleaned_up_line: Path2D = Path2D.new()
	cleaned_up_line.curve = Curve2D.new()
	var last_intersected:=false
	
	if custom_fill_start:
		if side_hint=="right":
			if custom_right_start:
				cleaned_up_line.curve.add_point(custom_right_start.position)
		if side_hint=="left":
			if custom_left_start:
				cleaned_up_line.curve.add_point(custom_left_start.position)
	
	lines_array=get_lines_array(dirty_line)
	
	for i in lines_array.size():
		var line:=lines_array[i] 
		if not last_intersected: # Adds point if last line didn't intersect
			cleaned_up_line.curve.add_point(line[0])
		
		if lines_array.size()-1==i: # Adds point if this is the last line
			cleaned_up_line.curve.add_point(line[1])
			break
		
		var next_line:=lines_array[i+1]
		var intersecting_point = Geometry2D.segment_intersects_segment(line[0], 
										   line[1], next_line[0], next_line[1])
		
		if intersecting_point: # Adds intersecting point rather than end point
			cleaned_up_line.curve.add_point(intersecting_point)
			last_intersected=true
		elif not line[1]==next_line[0]: # Adds end point rather than intersecting point
			cleaned_up_line.curve.add_point(line[1])
			last_intersected=false
	
	if custom_fill_end:
		if side_hint=="right":
			if custom_right_end:
				cleaned_up_line.curve.add_point(custom_right_end.position)
		if side_hint=="left":
			if custom_left_end:
				cleaned_up_line.curve.add_point(custom_left_end.position)
	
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
	
