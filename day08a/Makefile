.PHONY: run

out/day08a: *.odin
	mkdir -p out && odin build . -out:out/day08a -debug

run: out/day08a
	./out/day08a input
