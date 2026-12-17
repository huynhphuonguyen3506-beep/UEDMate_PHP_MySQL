/* Tra cứu thông tin địa điểm, sử dụng sơ đồ khuôn viên mới trong ban-do.html. */
(async function () {
  'use strict';
  const U = window.UEDMate;
  const UI = window.UEDUI;
  const errorBox = document.getElementById('map-error');
  const detail = document.getElementById('map-details');
  const picker = document.getElementById('map-location-picker');
  const emptyDetail = detail.innerHTML;

  try {
    if (!U?.client) throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    const [locations, departments, steps, procedures] = await Promise.all([
      UI.rows('locations'), UI.rows('departments'), UI.rows('procedure_steps'), UI.rows('procedures')
    ]);
    const E = U.escapeHtml;
    const procMap = UI.byId(procedures);
    const deptMap = UI.byId(departments);
    const locMap = UI.byId(locations);

    function showLocation(location, selectedDeptId) {
      const selected = departments.find(d => String(d.id) === String(selectedDeptId) && String(d.location_id) === String(location.id));
      const linked = departments.filter(d => String(d.location_id) === String(location.id))
        .sort((a, b) => Number(b === selected) - Number(a === selected));
      const url = U.safeImageUrl(selected?.image_url || location.image_url || linked[0]?.image_url);
      const img = '<img class="detail-image" src="' + E(url) + '" alt="Ảnh ' + E(location.name) + '">';
      const photo = url === U.config.DEFAULT_IMAGE ? img : '<a href="' + E(url) + '" target="_blank" rel="noopener" aria-label="Mở ảnh địa điểm kích thước gốc">' + img + '</a>';
      // Chỉ gắn phòng/tòa khi mã địa điểm khớp chính xác dữ liệu tra cứu.
      const rooms = window.UED_ASTAR_ROOMS || [];
      const nodes = window.UED_ASTAR_GRAPH?.nodes || [];
      const room = rooms.find(r => r.id.toUpperCase() === ('p-' + String(location.code || '')).toUpperCase());
      const building = room && nodes.find(n => n.type === 'building' && n.roomCode === room.building);
      const routeUrl = building ? 'chi-duong.html?toa=' + encodeURIComponent(building.id) + '&phong=' + encodeURIComponent(room.id) : 'chi-duong.html';
      const routeLink = '<div class="card-actions"><a class="btn btn-outline btn-sm" href="' + E(routeUrl) + '">' +
        (building ? 'Xem chỉ đường đến tòa →' : 'Chọn tòa để xem chỉ đường →') + '</a></div>' +
        '<p class="muted text-small">Tuyến chỉ đường có thể xem sau khi được quản trị viên công bố.</p>';
      const offices = linked.map(d => {
        const related = [...new Map(steps.filter(s => String(s.department_id) === String(d.id) && procMap.has(String(s.procedure_id)))
          .map(s => [String(s.procedure_id), procMap.get(String(s.procedure_id))])).values()];
        return '<div class="checklist-wrap"><strong>' + E(d.name) + '</strong><p class="text-small instruction mb-1">' + E(d.functions || 'Chưa có thông tin.') + '</p><p class="text-small muted mb-1">' + E(d.working_hours || 'Giờ làm việc chưa cập nhật') + '</p>' +
          (related.length ? '<p class="text-small mb-1">Quy trình liên quan: ' + related.map(p => E(p.title)).join(', ') + '</p>' : '') +
          '<a class="text-link text-small" href="phong-ban.html">Xem thông tin phòng ban →</a></div>';
      }).join('');
      detail.innerHTML = photo + '<h2 class="mt-2">' + E(location.name) + '</h2><p class="muted text-small">' +
        E([location.code, location.floor].filter(Boolean).join(' · ')) + '</p><p class="instruction">' + E(location.description || 'Chưa có mô tả.') +
        '</p>' + routeLink + '<h3>Phòng ban tại đây</h3>' + (offices || '<p class="muted text-small">Chưa có phòng ban được gắn với địa điểm này.</p>');
    }

    function selectLocation(id, deptId) {
      const location = locMap.get(String(id));
      picker.value = location ? String(location.id) : '';
      if (!location) {
        detail.innerHTML = emptyDetail;
        U.showMessage(errorBox, id ? 'Không tìm thấy địa điểm được chọn.' : '', 'warning');
        return;
      }
      showLocation(location, deptId);
      U.showMessage(errorBox, '', 'info');
    }

    for (const location of locations.slice().sort((a, b) => String(a.name || '').localeCompare(String(b.name || ''), 'vi'))) {
      picker.add(new Option([location.code, location.name].filter(Boolean).join(' · '), String(location.id)));
    }
    picker.disabled = false;
    picker.addEventListener('change', () => selectLocation(picker.value));

    const params = new URLSearchParams(window.location.search);
    const deptId = params.get('dept_id');
    const dept = deptId ? deptMap.get(deptId) : null;
    const id = dept?.location_id || params.get('loc_id');
    if (id || deptId || params.get('loc_id')) {
      const legacySection = document.getElementById('legacy-lookup');
      if (legacySection) legacySection.open = true;
      if (id) selectLocation(id, deptId);
      else if (deptId && !dept) U.showMessage(errorBox, 'Không tìm thấy phòng ban được chọn.', 'warning');
      else if (dept && !dept.location_id) U.showMessage(errorBox, 'Phòng ban này đang chờ bổ sung vị trí.', 'info');
      else U.showMessage(errorBox, 'Không tìm thấy địa điểm được chọn.', 'warning');
      setTimeout(() => (id && locMap.has(String(id)) ? detail : errorBox).scrollIntoView?.({behavior:'smooth',block:'start'}), 0);
    }
  } catch (error) {
    UI.error(errorBox, error);
  }
}());
