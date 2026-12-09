.PHONY: run

out/day08b: *.odin
	mkdir -p out && odin build . -out:out/day08b -o:speed

run: out/day08b
	./out/day08b input
