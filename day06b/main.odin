package main

import "core:fmt"
import "core:math/linalg"
import "core:os"
import "core:strconv"

Config :: struct {
	p1_actual_pos: [2]f32,
	p2_actual_pos: [2]f32,
	p3_actual_pos: [2]f32,
	query_id:      int,
}

main :: proc() {
	data := data_from_args()
	defer delete(data)
	graph, ok := graph_load(data)
	config := config_from_args()

	err := graph_set_node_positions(graph)
	if err != nil {
		fmt.eprintf("ERROR: Could not set node positions: {}\n", err)
		os.exit(1)
	}

	p1 := graph.nodes[graph.index_from_id[1]].pos
	p2 := graph.nodes[graph.index_from_id[2]].pos
	p3 := graph.nodes[graph.index_from_id[3]].pos

	p := matrix[3, 3]f32{
		p1.x, p2.x, p3.x,
		p1.y, p2.y, p3.y,
		1, 1, 1,
	}
	p_inverse := linalg.matrix3_inverse(p)
	q := matrix[3, 3]f32{
		config.p1_actual_pos.x, config.p2_actual_pos.x, config.p3_actual_pos.x,
		config.p1_actual_pos.y, config.p2_actual_pos.y, config.p3_actual_pos.y,
		1, 1, 1,
	}
	m := q * p_inverse

	query_node := graph.nodes[graph.index_from_id[config.query_id]]
	query_node_transformed := m * matrix[3, 1]f32{
				query_node.pos.x,
				query_node.pos.y,
				1,
			}

	fmt.printf("{},{}", query_node_transformed[0][0], query_node_transformed[0][1])
}

data_from_args :: proc() -> []byte {
	if len(os.args) < 9 {
		fmt.eprintf("Usage: {} INPUT_FILENAME p1x p1y p2x p2y p3x p3y id\n", os.args[0])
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

config_from_args :: proc() -> (config: Config) {
	p1x, p1x_ok := strconv.parse_f32(os.args[2])
	if !p1x_ok {
		fmt.eprintf("ERROR: Could not parse p1x {}\n", os.args[2])
		os.exit(1)
	}
	p1y, p1y_ok := strconv.parse_f32(os.args[3])
	if !p1y_ok {
		fmt.eprintf("ERROR: Could not parse p1y {}\n", os.args[3])
		os.exit(1)
	}
	config.p1_actual_pos = {p1x, p1y}

	p2x, p2x_ok := strconv.parse_f32(os.args[4])
	if !p2x_ok {
		fmt.eprintf("ERROR: Could not parse p2x {}\n", os.args[4])
		os.exit(1)
	}
	p2y, p2y_ok := strconv.parse_f32(os.args[5])
	if !p2y_ok {
		fmt.eprintf("ERROR: Could not parse p2y {}\n", os.args[5])
		os.exit(1)
	}
	config.p2_actual_pos = {p2x, p2y}

	p3x, p3x_ok := strconv.parse_f32(os.args[6])
	if !p3x_ok {
		fmt.eprintf("ERROR: Could not parse p3x {}\n", os.args[6])
		os.exit(1)
	}
	p3y, p3y_ok := strconv.parse_f32(os.args[7])
	if !p3y_ok {
		fmt.eprintf("ERROR: Could not parse p3y {}\n", os.args[7])
		os.exit(1)
	}
	config.p3_actual_pos = {p3x, p3y}

	query_id, query_id_ok := strconv.parse_int(os.args[8])
	if !query_id_ok {
		fmt.eprintf("ERROR: Could not parse query_id {}\n", os.args[8])
		os.exit(1)
	}
	config.query_id = query_id

	return
}
