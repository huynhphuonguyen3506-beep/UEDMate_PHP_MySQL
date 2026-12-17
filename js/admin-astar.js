/* Xét duyệt A*: trạng thái và bản công bố do PHP/MySQL quản lý. */
(async function () {
  'use strict';
  const U = window.UEDMate;
  const panel = document.getElementById('astar-admin-panel');
  const message = document.getElementById('astar-admin-message');
  const count = document.getElementById('astar-admin-count');
  const publication = document.getElementById('astar-admin-publication');
  const table = document.getElementById('astar-admin-edges');
  const svg = document.getElementById('astar-admin-svg');
  const caption = document.getElementById('astar-admin-map-caption');
  const publish = document.getElementById('astar-admin-publish');
  const unpublish = document.getElementById('astar-admin-unpublish');
  const showAll = document.getElementById('astar-admin-show-all');
  if (!panel || !U?.auth) return;

  async function request(url, options = {}) {
    let response, json;
    try {
      response = await fetch(url, { credentials: 'same-origin', cache: 'no-store', ...options });
      json = await response.json();
    } catch (_) {
      throw new Error('Không kết nối được máy chủ. Hãy kiểm tra Apache và MySQL.');
    }
    if (!response.ok || json.error) throw new Error(json.error?.message || 'Không thể tải dữ liệu.');
    return json.data;
  }
  async function post(payload) {
    const token = await request('api/auth.php?action=csrf');
    if (!token?.csrf_token) throw new Error('Không tạo được mã bảo vệ phiên.');
    return request('api/astar.php', {
      method: 'POST', headers: { 'Content-Type': 'application/json', 'X-CSRF-Token': token.csrf_token },
      body: JSON.stringify(payload)
    });
  }
  const append = (el, tag, text) => {
    const child = document.createElement(tag);
    child.textContent = text;
    el.appendChild(child);
    return child;
  };
  const showError = error => U.showMessage(message, error?.message || 'Không thể xử lý yêu cầu.', 'error');

  try {
    const current = await U.auth.requireAuth({ admin: true });
    if (!current) return;
    panel.hidden = false;
    const data = await request('api/astar.php?action=admin');
    const graph = data.graph, hash = data.graph_hash;
    if (!graph || !Array.isArray(graph.nodes) || !Array.isArray(graph.edges) || !hash) {
      throw new Error('Dữ liệu sơ đồ không hợp lệ.');
    }
    const nodes = new Map(graph.nodes.map(n => [n.id, n]));
    const reviews = data.reviews && typeof data.reviews === 'object' ? { ...data.reviews } : {};
    const pending = new Set(), selectors = new Map();
    let published = Boolean(data.published), busy = false;
    const nodeName = id => {
      const n = nodes.get(id);
      return n ? (n.type === 'junction' ? n.name : n.code + ' · ' + n.name) : id;
    };
    const ns = 'http://www.w3.org/2000/svg';
    function draw(edges, label) {
      svg.replaceChildren();
      for (const edge of edges) {
        const a = nodes.get(edge.from), b = nodes.get(edge.to);
        if (!a || !b) continue;
        const line = document.createElementNS(ns, 'line');
        line.setAttribute('x1', a.x); line.setAttribute('y1', a.y);
        line.setAttribute('x2', b.x); line.setAttribute('y2', b.y);
        line.setAttribute('class', 'route-map-line'); svg.appendChild(line);
        if (label) {
          const txt = document.createElementNS(ns, 'text');
          txt.setAttribute('x', (a.x + b.x) / 2); txt.setAttribute('y', (a.y + b.y) / 2 - 3);
          txt.setAttribute('class', 'route-map-text'); txt.textContent = edge.id; svg.appendChild(txt);
        }
      }
    }
    function update() {
      const reviewed = graph.edges.filter(e => ['ok', 'blocked'].includes(reviews[e.id])).length;
      const active = graph.edges.filter(e => reviews[e.id] === 'ok').length;
      count.textContent = `Đã kiểm tra ${reviewed}/${graph.edges.length} đoạn; ${active} đoạn được đánh dấu đi được.`;
      publication.textContent = published
        ? 'Đang có tuyến đã công bố. Thay đổi mới chỉ áp dụng khi công bố lại.'
        : 'Chưa công bố tuyến. Người dùng chưa thể xem đường đi.';
      for (const [id, select] of selectors) select.disabled = busy || pending.has(id);
      publish.disabled = busy || pending.size > 0 || reviewed !== graph.edges.length;
      unpublish.disabled = busy || pending.size > 0 || !published;
    }
    for (const edge of graph.edges) {
      const tr = document.createElement('tr');
      append(tr, 'th', edge.id);
      append(tr, 'td', nodeName(edge.from) + ' ↔ ' + nodeName(edge.to));
      const td = document.createElement('td'), select = document.createElement('select');
      selectors.set(edge.id, select);
      select.setAttribute('aria-label', 'Kết quả kiểm tra đoạn ' + edge.id);
      for (const [value, label] of [['unknown', 'Chưa kiểm tra'], ['ok', 'Đã khảo sát, đi được'], ['blocked', 'Không đi được']]) {
        const option = append(select, 'option', label); option.value = value;
      }
      select.value = reviews[edge.id] || 'unknown';
      select.addEventListener('change', async () => {
        const old = reviews[edge.id] || 'unknown', next = select.value;
        pending.add(edge.id); select.disabled = true; update();
        try {
          await post({ action: 'review', graph_hash: hash, edge_id: edge.id, status: next });
          if (next === 'unknown') delete reviews[edge.id]; else reviews[edge.id] = next;
          U.showMessage(message, 'Đã lưu kết quả kiểm tra đoạn ' + edge.id + '.', 'success');
        } catch (error) { select.value = old; showError(error); }
        finally { pending.delete(edge.id); select.disabled = false; update(); }
      });
      td.appendChild(select); tr.appendChild(td);
      const action = document.createElement('td'), button = append(action, 'button', 'Xem');
      button.type = 'button'; button.className = 'btn btn-outline btn-sm';
      button.addEventListener('click', () => {
        draw([edge], true); caption.textContent = edge.id + ': ' + nodeName(edge.from) + ' ↔ ' + nodeName(edge.to) + '.';
        document.getElementById('astar-admin-map').scrollIntoView?.({ behavior: 'smooth', block: 'center' });
      });
      tr.appendChild(action); table.appendChild(tr);
    }
    showAll.addEventListener('click', () => { draw(graph.edges, true); caption.textContent = 'Tất cả đoạn cần đối chiếu với thực tế.'; });
    publish.addEventListener('click', async () => {
      if (publish.disabled) return;
      busy = true; update();
      try {
        const result = await post({ action: 'publish', graph_hash: hash });
        published = true;
        U.showMessage(message, 'Đã công bố ' + result.approved_count + ' đoạn đi được.', 'success');
      } catch (error) { showError(error); }
      finally { busy = false; update(); }
    });
    unpublish.addEventListener('click', async () => {
      if (unpublish.disabled) return;
      busy = true; update();
      try {
        await post({ action: 'unpublish' });
        published = false;
        U.showMessage(message, 'Đã tạm ngừng tuyến chỉ đường.', 'success');
      } catch (error) { showError(error); }
      finally { busy = false; update(); }
    });
    update();
  } catch (error) { showError(error); }
}());
