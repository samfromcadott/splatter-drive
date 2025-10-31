extends GridMap

const MAP_SIZE := 8
const RANGE := 60.0

const CROSS = 0
const DEAD_END = 1
const ELBOW = 2
const STRAIGHT = 3
const TEE = 4

var hall_types := [
	#Cell.new(Cell.RIGHT, DEAD_END, 0),
	#Cell.new(Cell.LEFT, DEAD_END, 10),
	Cell.new(Cell.LEFT|Cell.RIGHT, STRAIGHT, 0),
	#Cell.new(Cell.DOWN, DEAD_END, 22),
	Cell.new(Cell.DOWN|Cell.RIGHT, ELBOW, 0),
	Cell.new(Cell.DOWN|Cell.LEFT, ELBOW, 22),
	Cell.new(Cell.DOWN|Cell.LEFT|Cell.RIGHT, TEE, 22),
	#Cell.new(Cell.UP, DEAD_END, 16),
	Cell.new(Cell.UP|Cell.RIGHT, ELBOW, 16),
	Cell.new(Cell.UP|Cell.LEFT, ELBOW, 10),
	Cell.new(Cell.UP|Cell.LEFT|Cell.RIGHT, TEE, 16),
	Cell.new(Cell.UP|Cell.DOWN, STRAIGHT, 22),
	Cell.new(Cell.UP|Cell.DOWN|Cell.RIGHT, TEE, 0),
	Cell.new(Cell.UP|Cell.DOWN|Cell.LEFT, TEE, 10),
	Cell.new(Cell.ALL, CROSS, 0),
]

func _ready() -> void:
	clear()

func generate_maze() -> void:
	for x in range(0, MAP_SIZE):
		for z in range(0, MAP_SIZE):
			add_cell(x, z)
			#var pos := Vector3(x, 0, z) * Cell.SIZE + Vector3(5,0,5)
			#var in_range = Globals.player.position.distance_to(pos) < RANGE
			#var cell_empty := is_empty(x, z)
#
			#if not cell_empty  and not in_range: clear_cell(x, z)
			#if cell_empty and in_range: add_cell(x, z)

#func _process(delta: float) -> void:
	#update_maze()
#
#func update_maze() -> void:
	## Loop over all cells in bounds
	#for x in range(0, MAP_SIZE):
		#for z in range(0, MAP_SIZE):
			#var pos := Vector3(x, 0, z) * Cell.SIZE + Vector3(5,0,5)
			#var in_range = Globals.player.position.distance_to(pos) < RANGE
			#var cell_empty := is_empty(x, z)
#
			#if not cell_empty  and not in_range: clear_cell(x, z)
			#if cell_empty and in_range: add_cell(x, z)

func add_cell(x: int, z: int) -> void:
	#set_cell_item(Vector3i(x,0,z), 0, 0)
	# Shuffle the list of halls
	var shuffled = hall_types.duplicate()
	shuffled.shuffle()

	# Loop over shuffled list
	for h in shuffled:
		if can_add(h, x, z):
			set_cell_item(Vector3i(x,0,z), h.index, h.orientation)
			break

func clear_cell(x: int, z: int) -> void:
	set_cell_item(Vector3i(x,0,z), INVALID_CELL_ITEM, 0)

func can_add(hall: Cell, x: int, z: int) -> bool:
	# Check if cell connects to adjacent
	# Up
	if z < MAP_SIZE-1 and not is_empty(x, z+1) and hall.opens_up() != get_cell(x, z+1).opens_down():
		return false
	# Down
	if z > 0 and not is_empty(x, z-1) and hall.opens_down() != get_cell(x, z-1).opens_up():
		return false
	# Left
	if x < MAP_SIZE-1 and not is_empty(x+1, z) and hall.opens_left() != get_cell(x+1, z).opens_right():
		return false
	# Right
	if x > 0 and not is_empty(x-1, z) and hall.opens_right() != get_cell(x-1, z).opens_left():
		return false
#
	# Check if an opening would leave tilemap
	if hall.open & Cell.UP and z == MAP_SIZE-1: # Up
		return false
	if hall.open & Cell.DOWN and z == 0: # Down
		return false
	if hall.open & Cell.LEFT and x == MAP_SIZE-1: # Left
		return false
	if hall.open & Cell.RIGHT and x == 0: # Right
		return false

	return true

func get_cell(x: int, z: int) -> Cell:
	# Get index and orietation of cell
	var coord := Vector3i(x,0,z)
	var index := get_cell_item(coord)
	var orientation := get_cell_item_orientation(coord)

	# Find the item in hall_types with the same index and orientation
	for h in hall_types:
		if h.index == index and h.orientation == orientation:
			return h

	return Cell.new(Cell.ALL, 0, 0) # Should never be reached

func is_empty(x: int, z: int) -> bool:
	return get_cell_item( Vector3i(x,0,z) ) == INVALID_CELL_ITEM
