package main

import "core:odin/tokenizer"
import "core:strconv"

Parser :: struct {
	tokens:   []tokenizer.Token,
	next_idx: int,
}

parser_init :: proc(str: string) -> Parser {
	t := tokenizer.Tokenizer{}
	parser := Parser{}
	tokens := make([dynamic]tokenizer.Token, 0)
	tokenizer.init(&t, str, "")
	for {
		tok := tokenizer.scan(&t)
		if tok.kind == .EOF {break}
		append(&tokens, tok)
	}
	parser.tokens = tokens[:]
	return parser
}

parser_delete :: proc(p: Parser) {
	delete(p.tokens)
}

parser_next_token :: proc(
	p: ^Parser,
	expect_kind: tokenizer.Token_Kind = nil,
	expect_text: string = "",
) -> (
	tokenizer.Token,
	bool,
) {
	if p.next_idx >= len(p.tokens) {
		return tokenizer.Token{}, false
	}
	tok := p.tokens[p.next_idx]
	if expect_kind != nil && tok.kind != expect_kind {
		return tokenizer.Token{}, false
	}
	if expect_text != "" && tok.text != expect_text {
		return tokenizer.Token{}, false
	}
	p.next_idx += 1
	return tok, true
}

parser_peek_token :: proc(p: ^Parser) -> (tokenizer.Token, bool) {
	if p.next_idx >= len(p.tokens) {
		return tokenizer.Token{}, false
	}
	tok := p.tokens[p.next_idx]
	return tok, true
}

parser_parse_all :: proc(p: ^Parser, instr: ^Instructions) -> bool {
	for true {
		parser_next(p, instr) or_break
	}
	return true
}

parser_next :: proc(p: ^Parser, instr: ^Instructions) -> (ok: bool) {
	name_token := parser_next_token(p, .Ident) or_return
	is_token := parser_next_token(p, .Ident, "is") or_return

	next_token := parser_next_token(p) or_return
	switch next_token.text {
	case "at":
		x_token := parser_next_token(p, .Integer) or_return
		x := strconv.parse_int(x_token.text) or_return
		parser_next_token(p, .Comma) or_return
		y_token := parser_next_token(p, .Integer) or_return
		y := strconv.parse_int(y_token.text) or_return
		loc_index := instr_add_location(instr, name_token.text)
		append(&instr.instructions, {location_index = loc_index, pos = PosAbsolute{x, y}})
	case "between":
		from_token := parser_next_token(p, .Ident) or_return
		from_index := instr_add_location(instr, from_token.text)
		parser_next_token(p, .Ident, "and") or_return
		to_token := parser_next_token(p, .Ident) or_return
		to_index := instr_add_location(instr, to_token.text)
		loc_index := instr_add_location(instr, name_token.text)
		append(
			&instr.instructions,
			{location_index = loc_index, pos = PosBetween{from_index, to_index}},
		)
	case "+", "-":
		sign := next_token.text
		dx_token := parser_next_token(p, .Integer) or_return
		dx := strconv.parse_int(dx_token.text) or_return
		if sign == "-" {dx = -dx}
		parser_next_token(p, .Comma) or_return
		sign_token := parser_next_token(p) or_return
		if sign_token.kind != .Sub && sign_token.kind != .Add {
			return false
		}
		dy_token := parser_next_token(p, .Integer) or_return
		dy := strconv.parse_int(dy_token.text) or_return
		if sign_token.kind == .Sub {dy = -dy}
		parser_next_token(p, .Ident, "from") or_return
		from_token := parser_next_token(p, .Ident) or_return
		from_index := instr_add_location(instr, from_token.text)
		loc_index := instr_add_location(instr, name_token.text)
		append(
			&instr.instructions,
			{location_index = loc_index, pos = PosRelative{dx, dy, from_index}},
		)
	}

	return true
}
