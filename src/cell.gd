class_name Cell

const SIZE = 48.0

const UP = 0b1000
const DOWN = 0b0100
const LEFT = 0b0010
const RIGHT = 0b0001
const ALL = 0b1111

var open: int
var index: int
var orientation: int

func _init(e: int, i: int, o: int):
	open = e
	index = i
	orientation = o

func opens_up() -> bool:
	return open & UP != 0

func opens_down() -> bool:
	return open & DOWN != 0

func opens_left() -> bool:
	return open & LEFT != 0

func opens_right() -> bool:
	return open & RIGHT != 0
