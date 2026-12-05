package main

import "core:fmt"
import "core:os"

main :: proc() {
	data := data_from_args()
	defer delete(data)

	str := string(data)
	parser := parser_init(str)
	defer parser_delete(parser)

	ops, ok := parser_parse_all(&parser)
	defer delete(ops)

	possibilities := map[int]bool{}
	for idx1 in 0 ..< len(ops) {
		for idx2 in 0 ..< len(ops) {
			for idx3 in 0 ..< len(ops) {
				val := 0
				op1 := ops[idx1]
				op2 := ops[idx2]
				op3 := ops[idx3]
				val = op_apply(op1, val)
				val = op_apply(op2, val)
				val = op_apply(op3, val)
				possibilities[val] = true
			}
		}
	}
	sum := 0
	for k in possibilities {
		sum += k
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
