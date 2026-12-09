package main

import "core:fmt"
import "core:math"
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
	config.password_start += 100000000000000

	builder, err := strings.builder_make()
	if err != nil {
		fmt.eprintf("ERROR: {}\n", err)
		os.exit(1)
	}
	strings.write_string(&builder, config.seed)

	// the password would be written somewhere in the buffer in the next
	// iteration AFTER finishing this iteration
	iterations := int(
		(-1 + math.sqrt_f64(1.0 + 8.0 * f64(config.password_start - len(config.seed)))) / 2,
	)
	// at that point the buffer is this long
	seed_length_at_iterations := len(config.seed) + (iterations * (iterations + 1)) / 2

	for n := 1;; n += 1 {
		// buf = "abcdef"
		// n = 3
		start_idx := n - 1 // 2 -> 'c'
		end_idx := 2 * start_idx // 4 -> 'e'
		for idx := end_idx; idx >= start_idx; idx -= 1 {
			strings.write_byte(&builder, builder.buf[idx])
		}
		// this is all we need to construct iterations+1
		if len(builder.buf) >= 2 * (iterations + 1) {
			break
		}
	}
	chunk_after_iterations := strings.reverse(
		string(builder.buf[(iterations + 1):(1 + 2 * (iterations + 1))]),
	)
	password := chunk_after_iterations[(1 + config.password_start - seed_length_at_iterations):(1 +
		config.password_start -
		seed_length_at_iterations +
		config.password_len)]

	fmt.println(password)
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
