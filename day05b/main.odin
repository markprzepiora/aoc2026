package main

import "core:fmt"
import "core:os"

ReachableMap :: [10000]bool

main :: proc() {
	data := data_from_args()
	defer delete(data)

	str := string(data)
	parser := parser_init(str)
	defer parser_delete(parser)

	ops, ok := parser_parse_all(&parser)
	defer delete(ops)

	reachable_map: ReachableMap
	reachable_map[0] = true
	queue := make([dynamic]int, 0)
	defer delete(queue)
	append(&queue, 0)

	for len(queue) > 0 {
		val := pop(&queue)
		for op in ops {
			transformed_val := op_apply(op, val)
			if transformed_val >= len(reachable_map) || reachable_map[transformed_val] {
				continue
			}
			reachable_map[transformed_val] = true
			append(&queue, transformed_val)
		}
	}

	sum := 0
	for x in 0 ..< len(reachable_map) {
		if reachable_map[x] {
			sum += x
		}
	}
	fmt.println(sum)
}

data_from_args :: proc() -> []byte {
	if len(os.args) < 2 {
		fmt.eprintf("Usage: {} INPUT_FILENAME\n", os.args[0])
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
