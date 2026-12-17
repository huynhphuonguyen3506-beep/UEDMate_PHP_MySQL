/* A* on a weighted graph. Geometry is only an admissible lower bound. */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.UEDAStar = factory();
}(typeof globalThis !== 'undefined' ? globalThis : this, function () {
  'use strict';
  function findPath(graph, start, goal, options) {
    options = options || {};
    if (!graph || !Array.isArray(graph.nodes) || !Array.isArray(graph.edges)) throw new TypeError('Dữ liệu đồ thị không hợp lệ');
    const byId = new Map();
    for (const n of graph.nodes) {
      if (!n || typeof n.id !== 'string' || byId.has(n.id) || !Number.isFinite(n.x) || !Number.isFinite(n.y)) throw new TypeError('Điểm trên đồ thị không hợp lệ');
      byId.set(n.id, n);
    }
    if (!byId.has(start) || !byId.has(goal)) throw new TypeError('Điểm đầu hoặc điểm cuối không tồn tại');
    const adjacency = new Map(graph.nodes.map(n => [n.id, []]));
    let scale = Infinity;
    const statuses = options.statuses || {};
    const included = new Map();
    for (const edge of graph.edges) {
      if (!edge || !byId.has(edge.from) || !byId.has(edge.to) || !Number.isFinite(edge.weight) || edge.weight < 0) throw new TypeError('Đoạn đường không hợp lệ');
      const status = statuses[edge.id] || (edge.confirmed ? 'ok' : 'unknown');
      if (status === 'blocked' || (!options.allowTentative && status !== 'ok')) continue;
      included.set(edge.id, status);
      adjacency.get(edge.from).push({to: edge.to, edge});
      if (!edge.directed) adjacency.get(edge.to).push({to: edge.from, edge});
      const a=byId.get(edge.from), b=byId.get(edge.to), distance=Math.hypot(a.x-b.x,a.y-b.y);
      if (distance > 0) scale=Math.min(scale, edge.weight / distance);
    }
    if (!Number.isFinite(scale)) scale=0;
    const target=byId.get(goal);
    const h=id => { const n=byId.get(id); return Math.hypot(n.x-target.x,n.y-target.y)*scale; };
    const open=new Set([start]), g=new Map([[start,0]]), prev=new Map();
    while (open.size) {
      let current=null, best=Infinity;
      for (const id of open) { const score=g.get(id)+h(id); if (score < best) {best=score; current=id;} }
      if (current===goal) {
        const nodes=[goal], edges=[];
        while (current!==start) { const step=prev.get(current); edges.unshift(step.edge); current=step.from; nodes.unshift(current); }
        return {nodes, edges, cost:g.get(goal), usesTentative:edges.some(e=>included.get(e.id)!=='ok')};
      }
      open.delete(current);
      for (const next of adjacency.get(current)) {
        const candidate=g.get(current)+next.edge.weight;
        if (candidate < (g.has(next.to)?g.get(next.to):Infinity)) {
          g.set(next.to,candidate); prev.set(next.to,{from:current,edge:next.edge}); open.add(next.to);
        }
      }
    }
    return null;
  }
  return {findPath};
}));
