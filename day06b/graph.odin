package main

Node :: struct {
	// its numeric name from the input file
	id:                int,
	neighbour_indexes: [dynamic; 4]int,
	marked:            bool,
	pos:               [2]f32,
}

Graph :: struct {
	nodes:         [dynamic]Node,
	index_from_id: map[int]int,
}

FindCenterError :: enum {
	None,
	MissingLineStartNode,
	MissingLineNode,
	MissingLineEndNode,
}

graph_load :: proc(data: []u8) -> (Graph, bool) {
	str := string(data)
	parser := parser_init(str)
	defer parser_delete(parser)

	parsed_lines, ok := parser_parse_all(&parser)
	defer delete(parsed_lines)
	if !ok {
		return Graph{}, false
	}

	graph := Graph{}
	for line in parsed_lines {
		for end_id in line.end_ids {
			graph_connect_nodes(&graph, line.start_id, end_id)
		}
	}
	return graph, true
}

graph_connect_nodes :: proc(graph: ^Graph, id1: int, id2: int) {
	index1, ok1 := graph.index_from_id[id1]
	if !ok1 {
		index1 = len(graph.nodes)
		graph.index_from_id[id1] = index1
		append(&graph.nodes, {id = id1})
	}

	index2, ok2 := graph.index_from_id[id2]
	if !ok2 {
		index2 = len(graph.nodes)
		graph.index_from_id[id2] = index2
		append(&graph.nodes, {id = id2})
	}

	append(&graph.nodes[index1].neighbour_indexes, index2)
	append(&graph.nodes[index2].neighbour_indexes, index1)
}

graph_set_node_positions :: proc(graph: Graph) -> (err: FindCenterError) {
	width := sqrt(len(graph.nodes))

	// completely sweep an edge
	corner_node_index := graph_sweep_edge(graph) or_return
	corner_node := &graph.nodes[corner_node_index]

	// completely sweep all the lines before the other edge
	last_edge_node_index := corner_node_index
	last_edge_node := &graph.nodes[last_edge_node_index]
	repeat_count := width - 2
	for _ in 0 ..< repeat_count {
		next_edge_node_index, ok := graph_unmarked_neighbour_index_of_degree(
			graph,
			last_edge_node_index,
			3,
		)
		if !ok {return .MissingLineStartNode}
		next_edge_node := &graph.nodes[next_edge_node_index]
		next_edge_node.pos = last_edge_node.pos + {0, 1}
		graph_sweep_line(graph, next_edge_node_index, 4, 2) or_return
		last_edge_node_index = next_edge_node_index
		last_edge_node = &graph.nodes[last_edge_node_index]
	}

	// completely sweep other edge
	other_corner_node_index, ok := graph_unmarked_neighbour_index_of_degree(
		graph,
		last_edge_node_index,
		2,
	)
	if !ok {return .MissingLineStartNode}
	other_corner_node := &graph.nodes[other_corner_node_index]
	other_corner_node.pos = last_edge_node.pos + {0, 1}
	graph_sweep_line(graph, other_corner_node_index, 3) or_return

	return
}

graph_sweep_edge :: proc(graph: Graph) -> (corner_node_index: int, err: FindCenterError) {
	ok: bool
	corner_node_index, ok = graph_node_index_of_degree(graph, 2)
	if !ok {return 0, .MissingLineStartNode}
	err = graph_sweep_line(graph, corner_node_index, 3)
	return
}

graph_sweep_line :: proc(
	graph: Graph,
	start_node_idx: int,
	inside_deg: int,
	// if specified, the inside sweep line will only move to a node that has
	// exactly this many marked neighbours
	inside_require_marked_neighbours: int = -1,
) -> FindCenterError {
	width := sqrt(len(graph.nodes))

	start_node := &graph.nodes[start_node_idx]
	start_node.marked = true

	// number of nodes inside the sweep line, excluding the corners
	repeat_times := (width - 2)
	last_node_index := start_node_idx
	last_node := &graph.nodes[last_node_index]

	// find all the "inside" nodes along the edge
	for _ in 0 ..< repeat_times {
		next_node_index, ok := graph_unmarked_neighbour_index_of_degree(
			graph,
			last_node_index,
			inside_deg,
			inside_require_marked_neighbours,
		)
		if !ok {return .MissingLineNode}
		next_node := &graph.nodes[next_node_index]
		last_node = &graph.nodes[last_node_index]
		next_node.marked = true
		next_node.pos = last_node.pos + {1, 0}
		last_node_index = next_node_index
	}

	// find the other corner and mark it
	other_corner_node_index, ok := graph_unmarked_neighbour_index_of_degree(
		graph,
		last_node_index,
		inside_deg - 1,
		inside_require_marked_neighbours,
	)
	if !ok {return .MissingLineEndNode}
	other_corner_node := &graph.nodes[other_corner_node_index]
	other_corner_node.marked = true
	last_node_pos := graph.nodes[last_node_index].pos
	other_corner_node.pos = last_node_pos + {1, 0}

	return nil
}

graph_unmarked_neighbour_index_of_degree :: proc(
	graph: Graph,
	node_index: int,
	// the degree of the neighbour to find
	degree: int,
	// if specified, only return a neighbour that has exactly this many marked
	// neighbours
	require_marked_neighbours: int = -1,
) -> (
	int,
	bool,
) {
	node := graph.nodes[node_index]
	for neighbour_index in node.neighbour_indexes {
		neighbour := &graph.nodes[neighbour_index]
		condition := !neighbour.marked && len(neighbour.neighbour_indexes) == degree
		if require_marked_neighbours >= 0 {
			marked_count := graph_count_marked_neighbours(graph, neighbour_index)
			condition = condition && marked_count == require_marked_neighbours
		}
		if condition {
			return neighbour_index, true
		}
	}
	return 0, false
}

graph_count_marked_neighbours :: proc(graph: Graph, node_index: int) -> (count: int) {
	for neighbour_index in graph.nodes[node_index].neighbour_indexes {
		if graph.nodes[neighbour_index].marked {count += 1}
	}
	return
}

graph_node_index_of_degree :: proc(graph: Graph, degree: int) -> (int, bool) {
	for node, index in graph.nodes {
		if len(node.neighbour_indexes) == degree {
			return index, true
		}
	}
	return 0, false
}

@(private)
sqrt :: proc(x: int) -> int {
	if x <= 0 {return 0}
	if x == 1 {return 1}
	// integer square root using Newton's method
	r := x
	for {
		next_r := (r + x / r) / 2
		if next_r >= r {
			break
		}
		r = next_r
	}
	return r
}
