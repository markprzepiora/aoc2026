package main

import mm "./matrixmath"
import "core:mem"

solve_instructions :: proc(
	instr: Instructions,
	target_name: string,
) -> (
	x: f32,
	y: f32,
	ok: bool,
) {
	x = solve_instructions_dim(instr, target_name, 0) or_return
	y = solve_instructions_dim(instr, target_name, 1) or_return
	return x, y, true
}

solve_instructions_dim :: proc(
	instr: Instructions,
	target_name: string,
	dim: int,
) -> (
	val: f32,
	ok: bool,
) {
	m, err := matrix_from_instructions(instr, dim)
	defer mm.delete(m)
	if err != nil {return}
	mm.gaussian_elim(m)
	target_col := instr_find_location(instr, target_name) or_return
	target_row := mm.row_with_nonzero_in_col(m, target_col) or_return
	return mm.get(m, target_row, m.cols - 1), true
}

matrix_from_instructions :: proc(
	instr: Instructions,
	dim: int,
) -> (
	m: mm.Matrix,
	err: mem.Allocator_Error,
) {
	m = mm.create(len(instr.instructions), instr.locations_count + 1) or_return
	const_col := instr.locations_count
	for instruction, row in instr.instructions {
		switch p in instruction.pos {
		case PosAbsolute:
			// example: A = 123
			mm.set(m, row, instruction.location_index, 1)
			mm.set(m, row, const_col, dim == 0 ? f32(p.x) : f32(p.y))
		case PosRelative:
			// example: A = B + 123 <-> A - B = 123
			mm.set(m, row, instruction.location_index, 1)
			mm.set(m, row, p.from_location_index, -1)
			mm.set(m, row, const_col, dim == 0 ? f32(p.dx) : f32(p.dy))
		case PosBetween:
			// example: A = (B + C)/2 <-> A - B/2 - C/2 = 0
			mm.set(m, row, instruction.location_index, 1)
			mm.set(m, row, p.from_location_index, -0.5)
			mm.set(m, row, p.to_location_index, -0.5)
		}
	}
	return
}
