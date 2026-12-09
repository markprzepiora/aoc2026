package main

import "core:fmt"
import "core:odin/tokenizer"
import "core:strconv"
import "core:strings"

Error :: enum {
	None,
	LineMissing,
	SeedMissing,
	PasswordStartMissing,
	PasswordLengthMissing,
}

parse :: proc(text: ^string) -> (config: Config, err: Error) {
	line1, ok1 := strings.split_lines_iterator(text)
	line2, ok2 := strings.split_lines_iterator(text)
	line3, ok3 := strings.split_lines_iterator(text)
	if !ok1 || !ok2 || !ok3 {return Config{}, .LineMissing}

	_, _, seed := strings.partition(line1, "Seed: ")
	if seed == "" {
		err = .SeedMissing
		return
	}

	_, _, password_start_str := strings.partition(line2, "Password start: ")
	if password_start_str == "" {
		err = .PasswordStartMissing
		return
	}
	config.seed = seed

	password_start, password_start_ok := strconv.parse_int(password_start_str)
	if !password_start_ok {
		err = .PasswordStartMissing
		return
	}
	config.password_start = password_start

	_, _, password_len_str := strings.partition(line3, "Password length: ")
	if password_len_str == "" {
		err = .PasswordLengthMissing
		return
	}
	config.seed = seed

	password_len, password_len_ok := strconv.parse_int(password_len_str)
	if !password_len_ok {
		err = .PasswordLengthMissing
		return
	}
	config.password_len = password_len

	return
}
