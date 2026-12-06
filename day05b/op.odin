package main

Op :: union #no_nil {
	OpAppend,
	OpMultiply,
	OpDivide,
	OpReplace,
	OpOct,
	OpBackspace,
}

OpAppend :: struct {
	val: int,
}
OpMultiply :: struct {
	val: int,
}
OpDivide :: struct {
	val: int,
}
OpReplace :: struct {
	// both should be in 0..=9
	from: int,
	to:   int,
}
OpOct :: struct {}
OpBackspace :: struct {}

op_apply :: proc(op: Op, val: int) -> int {
	switch o in op {
	case OpAppend:
		return op_apply_append(o, val)
	case OpMultiply:
		return op_apply_multiply(o, val)
	case OpDivide:
		return op_apply_divide(o, val)
	case OpReplace:
		return op_apply_replace(o, val)
	case OpOct:
		return op_apply_oct(o, val)
	case OpBackspace:
		return op_apply_backspace(o, val)
	}
	unreachable()
}

op_apply_many :: proc(ops: []Op, val: int) -> int {
	val := val
	for op in ops {
		val = op_apply(op, val)
	}
	return val
}

op_apply_append :: proc(op: OpAppend, val: int) -> int {
	assert(0 <= op.val && op.val <= 9)
	return val * 10 + op.val
}

op_apply_multiply :: proc(op: OpMultiply, val: int) -> int {
	return val * op.val
}

op_apply_divide :: proc(op: OpDivide, val: int) -> int {
	return val / op.val
}

op_apply_replace :: proc(op: OpReplace, val: int) -> int {
	assert(0 <= op.from && op.from <= 9)
	assert(0 <= op.to && op.to <= 9)
	val := val
	new_val := 0
	add_multiplier := 1
	if val == 0 && op.from == 0 {
		return op.to
	}
	for val > 0 {
		// get right-most digit of current value
		right_digit := val % 10
		if right_digit == op.from {
			right_digit = op.to
		}
		new_val = new_val + add_multiplier * right_digit
		add_multiplier *= 10
		val /= 10
	}
	return new_val
}

op_apply_oct :: proc(op: OpOct, val: int) -> int {
	new_val := 0
	val := val
	add_multiplier := 1
	for val > 0 {
		right_digit := val % 8
		new_val = new_val + add_multiplier * right_digit
		add_multiplier *= 10
		val /= 8
	}
	return new_val
}

op_apply_backspace :: proc(op: OpBackspace, val: int) -> int {
	return val / 10
}
