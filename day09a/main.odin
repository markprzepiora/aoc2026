package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"

main :: proc() {
	data := data_from_args()
	defer delete(data)
	str := string(data)

	grid, err := parse(str)
	defer grid_delete(&grid)
	if err != nil {
		fmt.eprintf("ERROR: {}", err)
	}
	// grid_print(grid)
	// fmt.printf("\n----\n\n")

	for true {
		inferred := false
		for row in 0 ..< grid.rows {
			for col in 0 ..< grid.cols {
				if grid_infer_cell(&grid, row, col) {
					inferred = true
				}
			}
		}
		if !inferred { break }
	}
	// grid_print(grid)
	// fmt.printf("\n----\n\n")
	cost := grid_cost(grid)

	fmt.println(cost)
}

data_from_args :: proc() -> []byte {
	if len(os.args) < 2 {
		fmt.eprintf("Usage: {} INPUT_FILENAME", os.args[0])
		os.exit(1)
	}
	input_filename := os.args[1]
	data, err := os.read_entire_file(input_filename, context.allocator)
	if err != nil {
		fmt.eprintf("ERROR: Could not read file {}: {}\n", input_filename, err)
		os.exit(1)
	}
	return data
}
