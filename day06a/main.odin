package main

import "core:fmt"
import "core:os"

main :: proc() {
	data := data_from_args()
	defer delete(data)
	graph, ok := graph_load(data)
	if !ok {
		fmt.eprintf("ERROR: Could not load graph\n")
		os.exit(1)
	}

	center_node_index, find_center_err := graph_find_center_node(graph)
	if find_center_err != nil {
		fmt.eprintf("ERROR: Could not find center node: {}\n", find_center_err)
		os.exit(1)
	}
	center_node := &graph.nodes[center_node_index]
	fmt.println(center_node.id)
	// fmt.printf("center node: {}\n", center_node)
}

data_from_args :: proc() -> []byte {
	if len(os.args) < 2 {
		fmt.eprintf("Usage: {} INPUT_FILENAME\n", os.args[0])
		os.exit(1)
	}
	input_filename := os.args[1]
	data, err := os.read_entire_file(input_filename, context.allocator)
	if err != nil {
		fmt.eprintf("ERROR: Could not read file {}: {}\n", input_filename, err)
		os.exit(1)
	}
	return data
}
