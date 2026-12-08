package main

import "core:odin/tokenizer"
import "core:strconv"

Parser :: struct {
	tokens:   []tokenizer.Token,
	next_idx: int,
}

ParsedLine :: struct {
	start_id: int,
	end_ids:  [dynamic; 4]int,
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

parser_parse_all :: proc(p: ^Parser) -> ([]ParsedLine, bool) {
	parsed_lines := make([dynamic]ParsedLine, 0)
	for true {
		op := parser_next(p) or_break
		append(&parsed_lines, op)
	}
	return parsed_lines[:], true
}

parser_next :: proc(p: ^Parser) -> (parsed_line: ParsedLine, ok: bool) {
	start_id_token := parser_next_token(p, .Integer) or_return
	parsed_line.start_id = strconv.parse_int(start_id_token.text) or_return
	parser_next_token(p, .Sub) or_return
	for {
		end_id_token := parser_next_token(p, .Integer) or_return
		end_id := strconv.parse_int(end_id_token.text) or_return
		append(&parsed_line.end_ids, end_id)
		parser_next_token(p, .Comma) or_break
	}
	return parsed_line, true
}
