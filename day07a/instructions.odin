package main

Instructions :: struct {
	locations:       [dynamic]Location,
	index_from_name: map[string]int,
}

Location :: struct {
	index:         int,
	name:          string,
	pos:           Pos,
	evaluated:     bool,
	evaluated_pos: PosAbsolute,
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
		index = len(instr.locations)
		instr.index_from_name[name] = index
		append(&instr.locations, Location{index = index, name = name})
	}
	return index
}

instr_eval :: proc(instr: ^Instructions, index: int) -> (abs_pos: PosAbsolute, ok: bool) {
	loc := &instr.locations[index]
	if loc.evaluated {
		return loc.evaluated_pos, true
	}
	switch p in loc.pos {
	case PosAbsolute:
		loc.evaluated_pos = p
		loc.evaluated = true
		return loc.evaluated_pos, true
	case PosRelative:
		other_abs_pos := instr_eval(instr, p.from_location_index) or_return
		loc.evaluated_pos = PosAbsolute{other_abs_pos.x + p.dx, other_abs_pos.y + p.dy}
		loc.evaluated = true
		return loc.evaluated_pos, true
	case PosBetween:
		other1_abs_pos := instr_eval(instr, p.from_location_index) or_return
		other2_abs_pos := instr_eval(instr, p.to_location_index) or_return
		loc.evaluated_pos = PosAbsolute {
			(other1_abs_pos.x + other2_abs_pos.x) / 2,
			(other1_abs_pos.y + other2_abs_pos.y) / 2,
		}
		loc.evaluated = true
		return loc.evaluated_pos, true
	case:
		return PosAbsolute{}, false
	}
	unreachable()
}
