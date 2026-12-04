package main

import "core:fmt"
import "core:os"
import "core:strings"

GridValue :: enum {
	Empty,
	Filled,
}

ParsingError :: enum {
	InvalidGridValue,
	ColsMismatch,
	EmptyGrid,
}

InputError :: union {
	os.Error,
	ParsingError,
}

Input :: struct {
	grid: [][]GridValue,
}

main :: proc() {
	if len(os.args) < 2 {
		fmt.eprintf("Usage: {} INPUT_FILENAME\n", os.args[0])
		os.exit(1)
	}
	input_filename := os.args[1]
	input, err := input_parse(input_filename)
	if err != nil {
		fmt.eprintf("ERROR: Could not read file {}: {}\n", input_filename, err)
		os.exit(1)
	}
	fmt.println(input_count_squares(input))
}

input_parse :: proc(input_filename: string) -> (input: Input, input_error: InputError) {
	data := os.read_entire_file(input_filename, context.allocator) or_return
	defer delete(data, context.allocator)
	str := string(data)
	rows_count := 0
	cols_count := 0

	for line in strings.split_lines_iterator(&str) {
		rows_count += 1
		this_cols_count := 0
		for char in line {
			this_cols_count += 1
			if char != '.' && char != '#' {
				return input, .InvalidGridValue
			}
		}
		if cols_count > 0 && this_cols_count != cols_count {
			return input, .ColsMismatch
		}
		cols_count = this_cols_count
	}

	if rows_count == 0 || cols_count == 0 {
		return input, .EmptyGrid
	}

	input.grid = make([][]GridValue, rows_count)
	for row in 0 ..< rows_count {
		input.grid[row] = make([]GridValue, cols_count)
	}

	str = string(data)
	row := 0
	for line in strings.split_lines_iterator(&str) {
		for char, col in line {
			input.grid[row][col] = .Filled if char == '#' else .Empty
		}
		row += 1
	}

	return input, InputError{}
}

input_count_squares :: proc(input: Input) -> int {
	squares_count := 0
	for x in 0 ..< input_cols(input) {
		for y in 0 ..< input_rows(input) {
			squares_count += input_count_squares_at_x_y(input, x, y)
		}
	}
	return squares_count
}

input_count_squares_at_x_y :: proc(input: Input, x: int, y: int) -> int {
	if input_get(input, x, y) == .Empty {
		return 0
	}
	squares_count := 0
	rows := input_rows(input)
	cols := input_cols(input)
	max_w := cols - x
	max_h := rows - y
	for w in 1 ..< max_w {
		for h in 0 ..< max_h {
			if rotated_square_exists(input, x, y, w, h) {
				squares_count += 1
			}
		}
	}
	return squares_count
}

input_cols :: proc(input: Input) -> int {
	return len(input.grid[0])
}

input_rows :: proc(input: Input) -> int {
	return len(input.grid)
}

input_get :: proc(input: Input, x: int, y: int) -> GridValue {
	if y < 0 || y >= len(input.grid) {return .Empty}
	if x < 0 || x >= len(input.grid[y]) {return .Empty}
	return input.grid[y][x]
}

rotated_square_exists :: proc(input: Input, x: int, y: int, w: int, h: int) -> bool {
	return(
		input_get(input, x, y) == .Filled &&
		input_get(input, x + w, y + h) == .Filled &&
		input_get(input, x + w - h, y + h + w) == .Filled &&
		input_get(input, x + w - h - w, y + h + w - h) == .Filled \
	)
}
