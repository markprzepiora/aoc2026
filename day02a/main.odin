package main

import "core:fmt"
import "core:os"

main :: proc() {
	if len(os.args) < 2 {
		fmt.eprintf("Usage: {} INPUT_FILENAME\n", os.args[0])
		os.exit(1)
	}
	input_filename := os.args[1]
	data, err := os.read_entire_file(input_filename, context.allocator)
	if err != nil {
		fmt.eprintf("ERROR: could not read file {}\n", input_filename)
		os.exit(1)
	}
	defer delete(data, context.allocator)

	it := string(data)
	total_distance := 0
	current := 0

	loop: for char in it {
		next: int
		switch char {
		case 'r':
			next = 0
		case 'o':
			next = 1
		case 'y':
			next = 2
		case 'g':
			next = 3
		case 'b':
			next = 4
		case 'v':
			next = 5
		case:
			break loop
		}
		if next <= current {
			next += 6
		}
		total_distance += next - current
		current = next % 6
	}

	fmt.printf("{}", total_distance)
}
