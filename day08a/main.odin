package main

import "core:fmt"
import "core:os"
import "core:strings"

Config :: struct {
	seed:           string,
	password_start: int,
	password_len:   int,
}

main :: proc() {
	data := data_from_args()
	defer delete(data)
	str := string(data)
	config, ok := parse(&str)

	builder, err := strings.builder_make()
	if err != nil {
		fmt.eprintf("ERROR: {}\n", err)
		os.exit(1)
	}
	strings.write_string(&builder, config.seed)

	password_start_idx := config.password_start - 1
	password_end_idx := password_start_idx + config.password_len

	for n := 1;; n += 1 {
		// buf = "abcdef"
		// n = 3
		start_idx := n - 1 // 2 -> 'c'
		end_idx := 2 * start_idx // 4 -> 'e'
		for idx := end_idx; idx >= start_idx; idx -= 1 {
			strings.write_byte(&builder, builder.buf[idx])
		}
		if len(builder.buf) >= password_end_idx {
			break
		}
	}
	fmt.println(string(builder.buf[password_start_idx:password_end_idx]))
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
