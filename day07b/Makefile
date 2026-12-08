.PHONY: run

out/day07b: *.odin matrixmath/*.odin
	mkdir -p out && odin build . -out:out/day07b -debug

run: out/day07b
	./out/day07b input
