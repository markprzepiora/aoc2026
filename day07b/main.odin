package main

import "core:fmt"
import "core:os"

main :: proc() {
	data := data_from_args()
	defer delete(data)
	parser := parser_init(string(data))
	instr := Instructions{}
	ok := parser_parse_all(&parser, &instr)
	target_name := target_name_from_args()
	x, y, solver_ok := solve_instructions(instr, target_name)
	if solver_ok {
		fmt.printf("{},{}\n", x, y)
	}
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

target_name_from_args :: proc() -> string {
	if len(os.args) < 3 {
		return "X"
	} else {
		return os.args[2]
	}
}
