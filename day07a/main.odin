package main

import "core:fmt"
import "core:os"

Config :: struct {
	p1_actual_pos: [2]f32,
	p2_actual_pos: [2]f32,
	p3_actual_pos: [2]f32,
	query_id:      int,
}

main :: proc() {
	data := data_from_args()
	defer delete(data)
	parser := parser_init(string(data))

	instr := Instructions{}
	ok := parser_parse_all(&parser, &instr)

	shovel_index := instr_add_location(&instr, "SHOVEL")
	shovel_pos, ok2 := instr_eval(&instr, shovel_index)
	fmt.printf("{},{}\n", shovel_pos.x, shovel_pos.y)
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
