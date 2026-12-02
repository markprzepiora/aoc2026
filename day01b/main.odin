package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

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
	count_map := map[int]int{}
	for line in strings.split_lines_iterator(&it) {
		n, parse_ok := strconv.parse_int(line)
		if !parse_ok {
			fmt.eprintf("ERROR: unexpected line {}\n", line)
			os.exit(1)
		}
		existing_count, ok := count_map[n]
		if !ok {
			count_map[n] = 1
		} else {
			count_map[n] = count_map[n] + 1
		}
	}

	id1 := -1
	id2 := -1
	id3 := -1

	for id, count in count_map {
		n1 := count_map[id1] or_else 99999
		n2 := count_map[id2] or_else 99999
		n3 := count_map[id3] or_else 99999
		if count < n1 {
			id3 = id2
			id2 = id1
			id1 = id
		} else if count < n2 {
			id3 = id2
			id2 = id
		} else if count < n3 {
			id3 = id
		}
	}

	fmt.println(id1 * id2 * id3)
}
