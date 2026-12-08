package matrixmath

import "core:fmt"
import "core:mem"

Matrix :: struct {
	rows: int,
	cols: int,
	data: []f32,
}

create :: proc(rows: int, cols: int) -> (m: Matrix, err: mem.Allocator_Error) {
	m.rows = rows
	m.cols = cols
	m.data = make([]f32, rows * cols) or_return
	return m, nil
}

delete :: proc(m: Matrix) {
	mem.delete(m.data)
}

get :: proc(m: Matrix, row: int, col: int) -> f32 {
	return m.data[row * m.cols + col]
}

set :: proc(m: Matrix, row: int, col: int, value: f32) {
	m.data[row * m.cols + col] = value
}

set_row :: proc(m: Matrix, row: int, values: []f32) {
	assert(len(values) == m.cols)
	for val, col in values {
		set(m, row, col, val)
	}
}

scale_row :: proc(m: Matrix, row: int, factor: f32) {
	for col in 0 ..< m.cols {
		set(m, row, col, get(m, row, col) * factor)
	}
}

add_row_multiple :: proc(m: Matrix, target_row: int, source_row: int, factor: f32) {
	for col in 0 ..< m.cols {
		set(m, target_row, col, get(m, target_row, col) + get(m, source_row, col) * factor)
	}
}

swap_rows :: proc(m: Matrix, row_a: int, row_b: int) {
	if row_a == row_b {return}
	for col in 0 ..< m.cols {
		tmp := get(m, row_a, col)
		set(m, row_a, col, get(m, row_b, col))
		set(m, row_b, col, tmp)
	}
}

row_with_nonzero_in_col :: proc(m: Matrix, col: int, row_or_after: int = 0) -> (int, bool) {
	for row in row_or_after ..< m.rows {
		if get(m, row, col) != 0 {
			return row, true
		}
	}
	return 0, false
}

print :: proc(m: Matrix) {
	for row in 0 ..< m.rows {
		fmt.printf("[ ")
		for col in 0 ..< m.cols {
			fmt.printf("{}", get(m, row, col))
			if col != m.cols - 1 {
				fmt.printf(", ")
			} else {
				fmt.printf("] \n")
			}
		}
	}
}

gaussian_elim :: proc(m: Matrix) {
	row := 0
	col := 0

	for true {
		if row >= m.rows || col >= m.cols {
			break
		}

		nonzero_row, ok := row_with_nonzero_in_col(m, col, row)
		if !ok {
			col += 1
			continue
		}

		swap_rows(m, row, nonzero_row)
		scale_row(m, row, 1.0 / get(m, row, col))
		for other_row in 0 ..< m.rows {
			if row != other_row {
				val := get(m, other_row, col)
				if val != 0 {
					add_row_multiple(m, other_row, row, -val)
				}
			}
		}

		row += 1
		col += 1
	}
}

gaussian_elim2 :: proc(m: Matrix) {
	row := 0
	col := 0
	nonzero_row, ok := row_with_nonzero_in_col(m, col, row)
	if !ok {
		fmt.eprintf("ERROR: no nonzero value in col {}\n", col)
	}
	swap_rows(m, row, nonzero_row)
	scale_row(m, row, 1.0 / get(m, row, col))
	for other_row in 0 ..< m.rows {
		if row != other_row {
			val := get(m, other_row, col)
			if val != 0 {
				add_row_multiple(m, other_row, row, -val)
			}
		}
	}

	row += 1
	col += 1
	nonzero_row, ok = row_with_nonzero_in_col(m, col, row)
	if !ok {
		fmt.eprintf("ERROR: no nonzero value in col {}\n", col)
	}
	swap_rows(m, row, nonzero_row)
	scale_row(m, row, 1.0 / get(m, row, col))
	for other_row in 0 ..< m.rows {
		if row != other_row {
			val := get(m, other_row, col)
			if val != 0 {
				add_row_multiple(m, other_row, row, -val)
			}
		}
	}
}
