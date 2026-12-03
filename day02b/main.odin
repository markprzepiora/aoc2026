package main

import "core:fmt"
import "core:os"
import "core:slice"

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

	counts := [6]int{}

	loop: for char in it {
		next: int
		switch char {
		case 'r':
			counts[0] += 1
		case 'o':
			counts[1] += 1
		case 'y':
			counts[2] += 1
		case 'g':
			counts[3] += 1
		case 'b':
			counts[4] += 1
		case 'v':
			counts[5] += 1
		case:
			break loop
		}
	}

	cursor := 0
	next := 0
	total_distance := 0

	for any_remaining(counts[:]) {
		for counts[next] == 0 {
			next += len(counts) - 1
			next = next % len(counts)
		}
		distance := next - cursor if next > cursor else next + len(counts) - cursor
		total_distance += distance
		counts[next] -= 1
		cursor = next
	}

	fmt.println(total_distance)
}

any_remaining :: proc(counts: []int) -> bool {
	return !slice.all_of(counts, 0)
}
