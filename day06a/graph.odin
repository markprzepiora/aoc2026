package main

/*

Square of width w:

  1  2  3  …  w

1 +--+--+--+--+
  |  |  |  |  |
2 +--+--+--+--+
  |  |  |  |  |
3 +--+--+--+--+
  |  |  |  |  |
⋮ +--+--+--+--+
  |  |  |  |  |
w +--+--+--+--+

sweep edge:
- start with corner (degree 2)
- mark the corner
- move to adjacent, unmarked degree <= 3 nodes
- stop when you reach degree 2 node

#--#--#--#--#
|  |  |  |  |
A--+--+--+--+
|  |  |  |  |
+--+--+--+--+
|  |  |  |  |
+--+--+--+--+
|  |  |  |  |
+--+--+--+--+

sweep line (repeat: ((w-1)/2 - 1) times)
- start with the other node connected to the corner (A)
- mark it
- move to adjacent, unmarked degree <= 4 nodes connected to 2 marked nodes
- stop when you reach degree 3 node

final sweep:
- like above, but only move (w-1)/2 + 1 nodes inside. that node is the center

*/

Node :: struct {
	// its numeric name from the input file
	id:                int,
	neighbour_indexes: [dynamic; 4]int,
	marked:            bool,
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

graph_find_center_node :: proc(graph: Graph) -> (center_node_index: int, err: FindCenterError) {
	// completely sweep an edge
	corner_node_index := graph_sweep_edge(graph) or_return
	corner_node := &graph.nodes[corner_node_index]

	last_edge_node_index := corner_node_index
	width := sqrt(len(graph.nodes))

	// completely sweep all the lines BEFORE the center line
	repeat_count := (width - 1) / 2 - 1
	for _ in 0 ..< repeat_count {
		edge_node_index, ok := graph_unmarked_neighbour_index_of_degree(
			graph,
			last_edge_node_index,
			3,
		)
		if !ok {return 0, .MissingLineStartNode}
		graph_sweep_line(graph, edge_node_index, 4, 2) or_return
		last_edge_node_index = edge_node_index
	}

	// partially sweep the center line, stopping at the center node
	center_edge_node_index, ok := graph_unmarked_neighbour_index_of_degree(
		graph,
		last_edge_node_index,
		3,
	)
	if !ok {return 0, .MissingLineStartNode}
	center_node_index = center_edge_node_index
	for _ in 0 ..< (width - 1) / 2 {
		center_node := &graph.nodes[center_node_index]
		center_node.marked = true
		center_node_index, ok = graph_unmarked_neighbour_index_of_degree(
			graph,
			center_node_index,
			4,
			2,
		)
		if !ok {return 0, .MissingLineNode}
	}

	return center_node_index, nil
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
	// exactly this many unmarked neighbours
	inside_require_unmarked_neighbours: int = -1,
) -> FindCenterError {
	width := sqrt(len(graph.nodes))

	start_node := &graph.nodes[start_node_idx]
	start_node.marked = true

	// number of nodes inside the sweep line, excluding the corners
	repeat_times := (width - 2)
	last_node_index := start_node_idx

	// find all the "inside" nodes along the edge
	for _ in 0 ..< repeat_times {
		next_node_index, ok := graph_unmarked_neighbour_index_of_degree(
			graph,
			last_node_index,
			inside_deg,
			inside_require_unmarked_neighbours,
		)
		if !ok {return .MissingLineNode}
		next_node := &graph.nodes[next_node_index]
		next_node.marked = true
		last_node_index = next_node_index
	}

	// find the other corner and mark it
	other_corner_node_index, ok := graph_unmarked_neighbour_index_of_degree(
		graph,
		last_node_index,
		inside_deg - 1,
	)
	if !ok {return .MissingLineEndNode}
	other_corner_node := &graph.nodes[other_corner_node_index]
	other_corner_node.marked = true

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
