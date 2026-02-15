#import "Basic";

Graph :: struct {
    adjacency: [..] [..] int;  
    node_count: int;
}

make_graph :: (n: int) -> Graph {
    g: Graph;
    g.node_count = n;
    array_resize(*g.adjacency, n);
    return g;
}

add_edge :: (g: *Graph, from: int, to: int) {
    array_add(*g.adjacency[from] , to);
}

bfs :: (g: *Graph, start: int) -> [..] int {
    visited: [..] bool;
    array_resize(*visited, g.node_count);
    
    result: [..] int;
    queue: [..] int;
    
    array_add(*queue, start);
    visited[start] = true;
    
    while queue.count > 0 {
        // Dequeue from front
        current := queue[0] ;
        array_ordered_remove_by_index(*queue, 0);
        
        array_add(*result, current);
        
        for neighbor: g.adjacency[current] {
            if !visited[neighbor] {
                visited[neighbor] = true;
                array_add(*queue, neighbor);
            }
        }
    }
    
    array_free(visited);
    return result;
}

dfs_iterative :: (g: *Graph, start: int) -> [..] int {
    visited: [..] bool;
    array_resize(*visited, g.node_count);
    
    result: [..] int;
    stack: [..] int;
    
    array_add(*stack, start);
    
    while stack.count > 0 {
        // Pop from top
        current := pop(*stack);
        
        if visited[current] continue;
        visited[current] = true;
        
        array_add(*result, current);
        
        // Add neighbors in reverse for consistent ordering
        for < neighbor: g.adjacency[current] {
            if !visited[neighbor] {
                array_add(*stack, neighbor);
            }
        }
    }
    
    array_free(visited);
    return result;
}

dfs_recursive :: (g: *Graph, start: int) -> [..] int {
    visited: [..] bool;
    array_resize(*visited, g.node_count);
    
    result: [..] int;
    
    dfs_helper(g, start, *visited, *result);
    
    array_free(visited);
    return result;
}

dfs_helper :: (g: *Graph, node: int, visited: *[..] bool, result: *[..] int) {
    if (<<visited)[node] return;
    
    (<<visited)[node] = true;
    array_add(result, node);
    
    for neighbor: g.adjacency[node] {
        dfs_helper(g, neighbor, visited, result);
    }
}

// returns path of node indices from start to end, empty if no path
bfs_find_path :: (g: *Graph, start: int, end: int) -> [..] int {
    result: [..]int;
    
    if start == end return result;  // Empty path for same node
    
    visited: [..]bool;
    parent: [..]int;
    array_resize(*visited, g.node_count);
    array_resize(*parent, g.node_count);
    
    for i: 0..g.node_count-1 {
        parent[i] = -1;
    }
    
    queue: [..]int;
    array_add(*queue, start);
    visited[start] = true;
    
    found := false;
    while queue.count > 0 && !found {
        current := queue[0];
        array_ordered_remove_by_index(*queue, 0);
        
        for neighbor: g.adjacency[current] {
            if !visited[neighbor] {
                visited[neighbor] = true;
                parent[neighbor] = current;
                array_add(*queue, neighbor);
                
                if neighbor == end {
                    found = true;
                    break;
                }
            }
        }
    }
    
    if found {
        // Reconstruct path (as node sequence)
        current := end;
        while current != -1 {
            array_insert_at(*result, current, 0);
            current = parent[current];
        }
    }
    
    array_free(visited);
    array_free(parent);
    array_free(queue);
    
    return result;
}

are_connected :: (g: *Graph, a: int, b: int) -> bool {
    if a == b return true;
    path := bfs_find_path(g, a, b);
    connected := path.count > 0;
    array_free(path);
    return connected;
}


graph_demo :: () {
    g := make_graph(6);
    
    add_edge(*g, 0, 1);
    add_edge(*g, 0, 2);
    add_edge(*g, 1, 3);
    add_edge(*g, 1, 4);
    add_edge(*g, 2, 5);
    
    print("BFS from node 0: ");
    bfs_result := bfs(*g, 0);
    for bfs_result print("% ", it);
    print("\n");
    
    print("DFS from node 0: ");
    dfs_result := dfs_iterative(*g, 0);
    for dfs_result print("% ", it);
    print("\n");
}

