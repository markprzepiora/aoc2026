package main

import "core:fmt"
Piece :: enum {
	UD,
	LR,
	DR,
	LD,
	UR,
	UL,
}

Cell :: bit_set[Piece]

Grid :: struct {
	cols:  int,
	rows:  int,
	cells: []Cell,
}

grid_create :: proc(width: int, height: int, cells: []Cell) -> (Grid, bool) {
	if width * height == len(cells) {
		return Grid{cols = width, rows = height, cells = cells}, true
	} else {
		return Grid{}, false
	}
}

grid_delete :: proc(grid: ^Grid) {
	delete(grid.cells)
}

cell_obstacle :: proc() -> Cell {
	return Cell{}
}

cell_is_obstacle :: proc(cell: Cell) -> bool {
	return card(cell) == 0
}

cell_is_fully_specified :: proc(cell: Cell) -> bool {
	return card(cell) == 1
}

cell_any :: proc() -> Cell {
	return Cell{.UD, .LR, .DR, .LD, .UR, .UL}
}

grid_at :: proc(grid: Grid, row: int, col: int) -> Cell {
	if row < 0 || row >= grid.rows || col < 0 || col >= grid.cols {
		return cell_obstacle()
	}
	return grid.cells[grid.rows * row + col]
}

grid_set :: proc(grid: ^Grid, row: int, col: int, cell: Cell) {
	grid.cells[grid.rows * row + col] = cell
}

grid_row_cells :: proc(grid: Grid, row: int) -> []Cell {
	assert(row >= 0 && row < grid.rows)
	return grid.cells[(grid.rows * row):(grid.rows * row + grid.cols)]
}

grid_cannot_connect_up :: proc(grid: Grid, row: int, col: int) -> bool {
	return card({.UD, .DR, .LD} & grid_at(grid, row - 1, col)) == 0
}

grid_cannot_connect_right :: proc(grid: Grid, row: int, col: int) -> bool {
	return card({.LR, .LD, .UL} & grid_at(grid, row, col + 1)) == 0
}

grid_cannot_connect_left :: proc(grid: Grid, row: int, col: int) -> bool {
	return card({.LR, .DR, .UR} & grid_at(grid, row, col - 1)) == 0
}

grid_cannot_connect_down :: proc(grid: Grid, row: int, col: int) -> bool {
	return card({.UD, .UR, .UL} & grid_at(grid, row + 1, col)) == 0
}

cell_connected_up :: proc(cell: Cell) -> bool {
	return cell <= {.UD, .UR, .UL} && card(cell) > 0
}

cell_connected_right :: proc(cell: Cell) -> bool {
	return cell <= {.LR, .DR, .UR} && card(cell) > 0
}

cell_connected_down :: proc(cell: Cell) -> bool {
	return cell <= {.UD, .DR, .LD} && card(cell) > 0
}

cell_connected_left :: proc(cell: Cell) -> bool {
	return cell <= {.LR, .LD, .UL} && card(cell) > 0
}

grid_infer_cell :: proc(grid: ^Grid, row: int, col: int) -> bool {
	cell := grid_at(grid^, row, col)
	if cell_is_obstacle(cell) { return false }
	if cell_is_fully_specified(cell) { return false }

	up_possible := !grid_cannot_connect_up(grid^, row, col)
	right_possible := !grid_cannot_connect_right(grid^, row, col)
	down_possible := !grid_cannot_connect_down(grid^, row, col)
	left_possible := !grid_cannot_connect_left(grid^, row, col)

	has_connection_from_above := cell_connected_down(grid_at(grid^, row - 1, col))
	has_connection_from_right := cell_connected_left(grid_at(grid^, row, col + 1))
	has_connection_from_below := cell_connected_up(grid_at(grid^, row + 1, col))
	has_connection_from_left := cell_connected_right(grid_at(grid^, row, col - 1))

	if !left_possible && !up_possible && right_possible && down_possible {
		grid_set(grid, row, col, {.DR})
	} else if !up_possible && !right_possible && down_possible && left_possible {
		grid_set(grid, row, col, {.LD})
	} else if !right_possible && !down_possible && left_possible && up_possible {
		grid_set(grid, row, col, {.UL})
	} else if !down_possible && !left_possible && up_possible && right_possible {
		grid_set(grid, row, col, {.UR})
	} else if !up_possible && !down_possible && left_possible && right_possible {
		grid_set(grid, row, col, {.LR})
	} else if !left_possible && !right_possible && up_possible && down_possible {
		grid_set(grid, row, col, {.UD})
	} else if has_connection_from_above && has_connection_from_below {
		grid_set(grid, row, col, {.UD})
	} else if has_connection_from_left && has_connection_from_right {
		grid_set(grid, row, col, {.LR})
	} else if has_connection_from_above && has_connection_from_right {
		grid_set(grid, row, col, {.UR})
	} else if has_connection_from_right && has_connection_from_below {
		grid_set(grid, row, col, {.DR})
	} else if has_connection_from_below && has_connection_from_left {
		grid_set(grid, row, col, {.LD})
	} else if has_connection_from_left && has_connection_from_above {
		grid_set(grid, row, col, {.UL})
	} else {
		return false
	}

	return true
}

cell_to_str :: proc(cell: Cell) -> string {
	switch (cell) {
	case {.UD}:
		return "|"
	case {.LR}:
		return "-"
	case {.DR}:
		return "F"
	case {.LD}:
		return "7"
	case {.UR}:
		return "L"
	case {.UL}:
		return "J"
	case {}:
		return "#"
	case:
		return "."
	}
}

grid_cost :: proc(grid: Grid) -> int {
	cost := 0
	for row in 0 ..< grid.rows {
		for col in 0 ..< grid.cols {
			cost += grid_cell_cost(grid, row, col)
		}
	}
	return cost
}

grid_cell_cost :: proc(grid: Grid, row: int, col: int) -> int {
	cell := grid_at(grid, row, col)
	cell_cost := cell_cost(cell)
	multiplier := 1 + row + col * 1000
	return cell_cost * multiplier
}

cell_cost :: proc(cell: Cell) -> int {
	switch (cell) {
	case {.UD}:
		return 2
	case {.LR}:
		return 3
	case {.DR}:
		return 5
	case {.LD}:
		return 7
	case {.UR}:
		return 11
	case {.UL}:
		return 13
	case:
		return 0
	}
}

grid_print :: proc(grid: Grid) {
	for row in 0 ..< grid.rows {
		cells := grid_row_cells(grid, row)
		for cell in cells {
			fmt.printf("{}", cell_to_str(cell))
		}
		fmt.printf("\n")
	}
}
