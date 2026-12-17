/* Chỉ tính đường trên bản đồ đã được quản trị viên công bố. */
(async function () {
  'use strict';
  const draft = window.UED_ASTAR_GRAPH, rooms = window.UED_ASTAR_ROOMS, engine = window.UEDAStar;
  const start = document.getElementById('route-start'), building = document.getElementById('route-building');
  const room = document.getElementById('route-room'), roomInfo = document.getElementById('route-room-info');
  const result = document.getElementById('route-result'), svg = document.getElementById('route-svg');
  const previewButton = document.getElementById('route-preview');
  const availability = document.getElementById('route-availability');
  if (!draft || !rooms || !engine || !start || !building || !room || !svg || !result || !previewButton || !availability) return;

  let graph = draft, published = false;
  let unavailable = 'Tuyến chỉ đường chưa được công bố. Bạn vẫn có thể chọn phòng để xem thông tin.';
  try {
    const response = await fetch('api/astar.php?action=public', { credentials: 'same-origin', cache: 'no-store' });
    const payload = await response.json();
    if (!response.ok || payload.error) throw new Error('unavailable');
    if (payload.data?.published) {
      const candidate = payload.data.graph;
      if (!candidate || !Array.isArray(candidate.nodes) || !Array.isArray(candidate.edges) ||
          candidate.edges.some(edge => edge.confirmed !== true)) throw new Error('invalid_graph');
      graph = candidate;
      published = true;
    }
  } catch (_) {
    unavailable = 'Chưa tải được tuyến chỉ đường. Bạn vẫn có thể chọn phòng để xem thông tin; vui lòng thử lại sau.';
  }
  availability.textContent = published
    ? 'Tuyến được tính từ các đoạn đã được quản trị viên công bố. Vị trí trên sơ đồ mang tính tương đối.'
    : unavailable;
  previewButton.disabled = !published;
  result.textContent = published ? 'Chọn điểm đi và tòa cần đến để xem chỉ đường.' : unavailable;

  const byId = new Map(graph.nodes.map(n => [n.id, n]));
  const locations = graph.nodes.filter(n => n.type === 'gate' || n.type === 'building');
  const buildings = locations.filter(n => n.type === 'building');
  const option = (select, value, label) => {
    const o = document.createElement('option'); o.value = value; o.textContent = label; select.appendChild(o);
  };
  locations.forEach(n => option(start, n.id, n.code + ' · ' + n.name));
  buildings.forEach(n => option(building, n.id, n.code + ' · ' + n.name));
  const describeNode = id => {
    const n = byId.get(id); return n ? (n.type === 'junction' ? n.name : n.code + ' · ' + n.name) : id;
  };
  const append = (el, tag, text) => {
    const child = document.createElement(tag); child.textContent = text; el.appendChild(child); return child;
  };
  function renderRoom() {
    roomInfo.replaceChildren();
    const selected = rooms.find(r => r.id === room.value && r.building === byId.get(building.value)?.roomCode);
    if (!selected) {
      const n = byId.get(building.value);
      roomInfo.textContent = n && !n.roomCode ? 'Chưa có danh sách phòng của tòa này trong dữ liệu hiện có.' : 'Chọn phòng để xem tầng và vị trí trong tòa.';
      return;
    }
    append(roomInfo, 'strong', selected.name);
    append(roomInfo, 'p', selected.buildingName + ' · ' + selected.floorLabel);
    append(roomInfo, 'p', selected.position);
    for (const link of selected.links || []) {
      if (!/^(uploads\/[^?#]+|https:\/\/)/i.test(link.href || '')) continue;
      const a = append(roomInfo, 'a', link.name + ' ↗'); a.href = link.href; a.target = '_blank'; a.rel = 'noopener';
    }
  }
  function renderRooms(selectedId) {
    const n = byId.get(building.value), filtered = n ? rooms.filter(r => r.building === n.roomCode) : [];
    room.replaceChildren();
    option(room, '', !n ? 'Chọn tòa trước' : filtered.length ? 'Chọn phòng (nếu cần)' : 'Chưa có dữ liệu phòng');
    filtered.forEach(r => option(room, r.id, r.floorLabel + ' · ' + r.name));
    room.disabled = !filtered.length;
    if (selectedId && filtered.some(r => r.id === selectedId)) room.value = selectedId;
    renderRoom();
  }
  const ns = 'http://www.w3.org/2000/svg';
  function drawEdges(edges) {
    svg.replaceChildren();
    if (!edges || !edges.length) return;
    for (const e of edges) {
      const a = byId.get(e.from), b = byId.get(e.to);
      const line = document.createElementNS(ns, 'line');
      line.setAttribute('x1', a.x); line.setAttribute('y1', a.y);
      line.setAttribute('x2', b.x); line.setAttribute('y2', b.y);
      line.setAttribute('class', 'route-map-line'); svg.appendChild(line);
    }
    const ids = new Set(); edges.forEach(e => { ids.add(e.from); ids.add(e.to); });
    ids.forEach(id => {
      const n = byId.get(id), dot = document.createElementNS(ns, 'circle');
      dot.setAttribute('cx', n.x); dot.setAttribute('cy', n.y); dot.setAttribute('r', n.type === 'junction' ? 3 : 6);
      dot.setAttribute('class', 'route-map-dot'); svg.appendChild(dot);
    });
  }
  function clear() {
    svg.replaceChildren();
    result.textContent = published ? 'Chọn điểm đi và tòa cần đến để xem chỉ đường.' : unavailable;
  }
  function preview() {
    svg.replaceChildren(); result.replaceChildren();
    if (!published) { result.textContent = unavailable; return; }
    if (!start.value || !building.value) { result.textContent = 'Hãy chọn điểm xuất phát và tòa cần đến.'; return; }
    let path;
    try { path = engine.findPath(graph, start.value, building.value); }
    catch (_) { result.textContent = 'Không thể xử lý dữ liệu chỉ đường.'; return; }
    if (!path) { result.textContent = 'Chưa tìm được tuyến đã công bố giữa hai điểm này.'; return; }
    if (path.nodes.length === 1) {
      append(result, 'strong', 'Điểm đi và tòa đến trùng nhau.');
      append(result, 'span', 'Hãy xem thông tin phòng nếu đã chọn.'); return;
    }
    drawEdges(path.edges);
    append(result, 'strong', 'Tuyến đến tòa đã chọn');
    append(result, 'span', describeNode(start.value) + ' → ' + describeNode(building.value) + '.');
    append(result, 'p', 'Sơ đồ mang tính tương đối; không có chỉ dẫn trong nhà.');
  }
  building.addEventListener('change', () => { renderRooms(); clear(); });
  start.addEventListener('change', clear); room.addEventListener('change', renderRoom);
  previewButton.addEventListener('click', preview);
  document.getElementById('route-clear').addEventListener('click', clear);
  const params = new URLSearchParams(location.search);
  const inputCode = (params.get('toa') || '').toUpperCase();
  const aliases = { C4: 'D', N1: 'TX', N2: 'KN', N3: 'NT', TDTT: 'C2' };
  const code = aliases[inputCode] || inputCode;
  if (buildings.some(n => n.id === code)) building.value = code;
  renderRooms(params.get('phong'));
}());
