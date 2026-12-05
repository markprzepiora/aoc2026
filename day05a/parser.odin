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

parser_next_token :: proc(p: ^Parser) -> (tokenizer.Token, bool) {
	if p.next_idx >= len(p.tokens) {
		return tokenizer.Token{}, false
	}
	tok := p.tokens[p.next_idx]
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

parser_next :: proc(p: ^Parser) -> (op: Op, ok: bool) {
	open_bracket, ok1 := parser_next_token(p)
	if !ok1 || open_bracket.kind != .Open_Bracket {
		return op, false
	}
	tok1 := parser_next_token(p) or_return
	peek := parser_peek_token(p) or_return

	if tok1.kind == .Integer && peek.kind == .Close_Bracket {
		val := strconv.parse_int(tok1.text) or_return
		parser_next_token(p)
		return OpAppend{val}, true
	}

	if tok1.kind == .Mul && peek.kind == .Integer {
		val := strconv.parse_int(peek.text) or_return
		parser_next_token(p)
		close_bracket := parser_next_token(p) or_return
		if close_bracket.kind != .Close_Bracket {
			return op, false
		}
		return OpMultiply{val}, true
	}

	if tok1.kind == .Quo && peek.kind == .Integer {
		val := strconv.parse_int(peek.text) or_return
		parser_next_token(p)
		close_bracket := parser_next_token(p) or_return
		if close_bracket.kind != .Close_Bracket {
			return op, false
		}
		return OpDivide{val}, true
	}

	if tok1.kind == .Integer && peek.kind == .Arrow_Right {
		from := strconv.parse_int(tok1.text) or_return
		parser_next_token(p)
		tok3 := parser_next_token(p) or_return
		if tok3.kind != .Integer {
			return op, false
		}
		to := strconv.parse_int(tok3.text) or_return
		close_bracket := parser_next_token(p) or_return
		if close_bracket.kind != .Close_Bracket {
			return op, false
		}
		return OpReplace{from, to}, true
	}

	if tok1.kind == .Ident && tok1.text == "oct" && peek.kind == .Close_Bracket {
		parser_next_token(p)
		return OpOct{}, true
	}

	if tok1.kind == .Ident && tok1.text == "bksp" && peek.kind == .Close_Bracket {
		parser_next_token(p)
		return OpBackspace{}, true
	}

	return op, false
}

parser_parse_all :: proc(p: ^Parser) -> ([]Op, bool) {
	ops := make([dynamic]Op, 0)
	for true {
		op := parser_next(p) or_break
		append(&ops, op)
	}
	return ops[:], true
}
