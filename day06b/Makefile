.PHONY: run

out/day06b: *.odin
	mkdir -p out && odin build . -out:out/day06b -debug

run: out/day06b
	./out/day06b input
