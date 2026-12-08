package main

Instructions :: struct {
	locations_count: int,
	instructions:    [dynamic]Instruction,
	index_from_name: map[string]int,
}

Instruction :: struct {
	location_index: int,
	pos:            Pos,
}

Pos :: union {
	PosAbsolute,
	PosRelative,
	PosBetween,
}

PosAbsolute :: struct {
	x: int,
	y: int,
}

PosRelative :: struct {
	dx:                  int,
	dy:                  int,
	from_location_index: int,
}

PosBetween :: struct {
	from_location_index: int,
	to_location_index:   int,
}

instr_add_location :: proc(instr: ^Instructions, name: string) -> int {
	index, ok := instr.index_from_name[name]
	if !ok {
		index = instr.locations_count
		instr.index_from_name[name] = index
		instr.locations_count += 1
	}
	return index
}

instr_find_location :: proc(instr: Instructions, name: string) -> (int, bool) {
	return instr.index_from_name[name]
}
