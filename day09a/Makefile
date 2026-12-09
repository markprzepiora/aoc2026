.PHONY: run

out/day09a: *.odin
	mkdir -p out && odin build . -out:out/day09a -debug

run: out/day09a
	./out/day09a input
