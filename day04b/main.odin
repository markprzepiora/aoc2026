package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

MAX_PATTERN_LEN :: 10

Color :: enum {
	R,
	O,
	Y,
	G,
	B,
	V,
}

PatternChar :: union {
	Color,
}

Pattern :: []PatternChar

Instruction :: struct {
	chars: [MAX_PATTERN_LEN]Color,
	len:   int,
}

main :: proc() {
	data := data_from_args()
	defer delete(data)
	pattern := pattern_from_data(data)
	defer delete(pattern)
	prog_len := min_prog_len(pattern)
	fmt.println(prog_len)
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

pattern_from_data :: proc(data: []u8) -> Pattern {
	data := slice.filter(data, proc(char: u8) -> bool {
		return(
			char == '?' ||
			char == 'r' ||
			char == 'o' ||
			char == 'y' ||
			char == 'g' ||
			char == 'b' ||
			char == 'v' \
		)
	})
	defer delete(data)
	pattern := make(Pattern, len(data))
	for char, idx in data {
		switch char {
		case '?':
			pattern[idx] = nil
		case 'r':
			pattern[idx] = .R
		case 'o':
			pattern[idx] = .O
		case 'y':
			pattern[idx] = .Y
		case 'g':
			pattern[idx] = .G
		case 'b':
			pattern[idx] = .B
		case 'v':
			pattern[idx] = .V
		}
	}
	return pattern
}

min_prog_len :: proc(pattern: Pattern) -> int {
	for prog_len in 1 ..< len(pattern) {
		if any_possible(pattern, prog_len) {
			return prog_len
		}
	}
	return len(pattern)
}

any_possible :: proc(pattern: Pattern, prog_len: int) -> bool {
	if prog_len == len(pattern) {
		return true
	}
	for idx in 0 ..< prog_len {
		if !any_possible_at_index(pattern, prog_len, idx) {
			return false
		}
	}
	return true
}

// prog_len: program length
// idx:      the index in the program (idx < prog_len) to test for viability
any_possible_at_index :: proc(pattern: Pattern, prog_len: int, idx: int) -> bool {
	assert(idx < prog_len)
	idx := idx
	last_pattern_char := PatternChar{}
	for idx < len(pattern) {
		pattern_char := pattern[idx]
		if pattern_char != nil {
			if last_pattern_char != nil && pattern_char != last_pattern_char {
				return false
			}
			last_pattern_char = pattern_char
		}
		idx += prog_len
	}
	return true
}
