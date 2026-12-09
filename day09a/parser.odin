package main

import "core:strings"

ParseGridError :: enum {
	None,
	AllocationError,
	UnknownError,
	InvalidCharacter,
	InconsistentWidth,
}

parse :: proc(text: string) -> (grid: Grid, err: ParseGridError) {
	text := text
	cells, make_err := make([dynamic]Cell)
	if make_err != nil { return grid, .AllocationError }

	for line in strings.split_lines_iterator(&text) {
		line_len := len(line)
		if line_len == 0 { continue }
		if grid.cols > 0 && grid.cols != line_len {
			delete(cells)
			return grid, .InconsistentWidth
		}
		grid.cols = line_len
		grid.rows += 1
		for char in line {
			switch char {
			case '.':
				append(&cells, cell_any())
			case '#':
				append(&cells, cell_obstacle())
			case '|':
				append(&cells, Cell{.UD})
			case '-':
				append(&cells, Cell{.LR})
			case 'F':
				append(&cells, Cell{.DR})
			case '7':
				append(&cells, Cell{.LD})
			case 'L':
				append(&cells, Cell{.UR})
			case 'J':
				append(&cells, Cell{.UL})
			case:
				delete(cells)
				return grid, .InvalidCharacter
			}
		}
	}

	grid.cells = cells[:]
	return grid, .None
}
