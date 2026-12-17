/* Tên theo sơ đồ mới; điểm đánh dấu là vị trí tương đối trên chính ảnh đó. */
(function () {
  'use strict';
  const places = [
    {id:'A', code:'A', name:'Tòa nhà Khai Sáng', x:520, y:328, old:'Sơ đồ trước ghi là Nhà Hiệu bộ.', room:'A', kind:'a', aliases:'hieu bo'},
    {id:'A1', code:'A1', name:'Giảng đường Khai Tâm', x:425, y:466, old:'Trước đây ghi giảng đường A1.', room:'A1', kind:'a'},
    {id:'A2', code:'A2', name:'Tòa nhà Khai Trí', x:608, y:466, old:'Sơ đồ trước ghi văn phòng A2.', room:'A2', kind:'a'},
    {id:'A5', code:'A5', name:'Giảng đường Khuê Văn / Hội trường Hữu Nghị', x:519, y:211, old:'Sơ đồ trước ghi hội trường / giảng đường A5.', room:'A5', kind:'a'},
    {id:'A6', code:'A6', name:'Giảng đường Đoàn Kết', x:334, y:271, old:'Trước đây ghi giảng đường A6.', room:'A6', kind:'a'},
    {id:'B1', code:'B1', name:'Tòa nhà Khát Vọng', x:1093, y:396, old:'Sơ đồ trước ghi khu B1.', room:'B1'},
    {id:'B2', code:'B2', name:'Tòa nhà Sáng Tạo', x:1002, y:396, old:'Sơ đồ trước ghi khu thí nghiệm B2.', room:'B2'},
    {id:'B3', code:'B3', name:'Giảng đường Khám Phá', x:985, y:221, old:'Sơ đồ trước ghi giảng đường B3.', room:'B3'},
    {id:'B4', code:'B4', name:'Giảng đường Tri Thức', x:759, y:211, old:'Sơ đồ trước ghi giảng đường B4.'},
    {id:'B7', code:'B7', name:'Giảng đường B7', x:null, y:null, old:'Sơ đồ vừa cung cấp chưa thể hiện B7; chưa xác định vị trí trên hình.'},
    {id:'B8', code:'B8', name:'Giảng đường B8', x:null, y:null, old:'Sơ đồ vừa cung cấp chưa thể hiện B8; chưa xác định vị trí trên hình.'},
    {id:'C1', code:'C1', name:'Tòa nhà Ước Mơ / Trung tâm học liệu và CNTT', x:185, y:254, old:'Sơ đồ trước ghi thư viện C1.', kind:'c', aliases:'thu vien trung tam hoc lieu cong nghe thong tin'},
    {id:'C2', code:'C2', name:'Tòa nhà Chinh Phục', x:408, y:112, old:'Sơ đồ trước ghi nhà thể thao đa năng C2.', kind:'c', aliases:'nha the thao da nang'},
    {id:'C3', code:'C3', name:'Tòa nhà Cân Bằng', x:632, y:111, old:'Sơ đồ trước ghi nhà hoạt động đa năng C3.', room:'C3', kind:'c'},
    {id:'D', code:'D / C4', pin:'C4', name:'Giảng đường Sắc Màu', x:70, y:484, old:'D trên sơ đồ khuôn viên và C4 trên sơ đồ từng tầng cùng chỉ một tòa, theo xác nhận khi khảo sát.', room:'C4', kind:'c', aliases:'d c4 khoa giao duc nghe thuat'},
    {id:'TX', code:'N1 / TX', pin:'N1', name:'Ký túc xá Thanh Xuân', x:183, y:89, old:'Tòa nhà Thanh Xuân theo sơ đồ tên mới.', room:'TX', kind:'dorm', aliases:'ky tuc xa'},
    {id:'KN', code:'N2 / KN', pin:'N2', name:'Ký túc xá Kết Nối', x:72, y:194, old:'Tòa nhà Kết Nối theo sơ đồ tên mới.', room:'KN', kind:'dorm', aliases:'ky tuc xa'},
    {id:'NT', code:'N3 / NT', pin:'N3', name:'Ký túc xá Nghĩa Tình', x:72, y:345, old:'Tòa nhà Nghĩa Tình theo sơ đồ tên mới.', room:'NT', kind:'dorm', aliases:'ky tuc xa'}
  ];
  const list = document.getElementById('campus-list');
  const pins = document.getElementById('campus-pins');
  const search = document.getElementById('campus-search');
  const count = document.getElementById('campus-count');
  const empty = document.getElementById('campus-empty');
  const card = document.getElementById('campus-place-detail');
  const oldLookup = document.getElementById('legacy-lookup');
  if (!list || !pins || !search || !card) return;

  function norm(value) {
    return String(value || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      .replace(/đ/g, 'd').replace(/[^a-z0-9]+/g, ' ').trim();
  }
  let selected = '';
  const controls = new Map();
  const gateControls = new Map();
  for (const place of places) {
    const pin = document.createElement('button');
    pin.type = 'button';
    pin.className = 'campus-pin' + (place.kind ? ' kind-' + place.kind : '');
    pin.style.left = ((place.x / 1163) * 100).toFixed(3) + '%';
    pin.style.top = ((place.y / 827) * 100).toFixed(3) + '%';
    pin.textContent = place.pin || place.code;
    pin.setAttribute('aria-label', place.code + ': ' + place.name);
    pin.setAttribute('aria-pressed', 'false');
    pin.title = place.code + ' · ' + place.name;
    const mapped = Number.isFinite(place.x) && Number.isFinite(place.y);
    if (mapped) pins.appendChild(pin);

    const entry = document.createElement('button');
    entry.type = 'button';
    entry.className = 'campus-list-button';
    entry.setAttribute('aria-pressed', 'false');
    const badge = document.createElement('span');
    badge.className = 'campus-list-code'; badge.textContent = place.code;
    const label = document.createElement('span');
    label.className = 'campus-list-label'; label.textContent = place.name + (mapped ? '' : ' (chưa có vị trí trên sơ đồ này)');
    entry.appendChild(badge); entry.appendChild(label);
    list.appendChild(entry);
    controls.set(place.id, {pin, entry, place});
    pin.addEventListener('click', () => selectPlace(place.id));
    entry.addEventListener('click', () => {
      selectPlace(place.id);
      card.scrollIntoView?.({behavior:'smooth', block:'center'});
    });
  }

  // Vị trí cổng đối chiếu với sơ đồ trước và ảnh, không phải tọa độ khảo sát.
  const gates = [
    {id:'G1', name:'Cổng chính', x:515, y:577, photo:'cong-chinh.png', detail:'Cổng chính theo sơ đồ trước và ảnh nhận diện.'},
    {id:'G2', name:'Cổng sinh viên / cổng giảng đường', x:1050, y:577, photo:'cong-sinh-vien.png', detail:'Cổng sinh viên và cổng giảng đường là cùng một cổng, theo xác nhận khi khảo sát.'},
    {id:'G3', name:'Cổng ký túc xá', x:115, y:577, photo:'cong-ky-tuc-xa.png', detail:'Cổng ký túc xá theo sơ đồ trước và ảnh nhận diện.'}
  ];
  for (const gate of gates) {
    const pin = document.createElement('button');
    pin.type = 'button'; pin.className = 'campus-pin kind-gate';
    pin.style.left = ((gate.x / 1163) * 100).toFixed(3) + '%';
    pin.style.top = ((gate.y / 827) * 100).toFixed(3) + '%';
    pin.textContent = gate.id; pin.title = gate.id + ' · ' + gate.name;
    pin.setAttribute('aria-label', gate.id + ': ' + gate.name);
    pin.setAttribute('aria-pressed', 'false');
    pins.appendChild(pin); gateControls.set(gate.id, {gate, pin});
    pin.addEventListener('click', () => selectGate(gate.id));
  }

  function selectPlace(id, roomId = '') {
    selected = id;
    const current = controls.get(id);
    if (!current) return;
    for (const [key, control] of controls) {
      const active = key === selected;
      control.pin.classList.toggle('is-active', active);
      control.entry.classList.toggle('is-active', active);
      control.pin.setAttribute('aria-pressed', String(active));
      control.entry.setAttribute('aria-pressed', String(active));
    }
    for (const control of gateControls.values()) {
      control.pin.classList.toggle('is-active', false);
      control.pin.setAttribute('aria-pressed', 'false');
    }
    card.replaceChildren();
    const tag = document.createElement('span');
    tag.className = 'campus-detail-code'; tag.textContent = current.place.code;
    const heading = document.createElement('h3'); heading.textContent = current.place.name;
    const description = document.createElement('p'); description.textContent = current.place.old;
    card.appendChild(tag); card.appendChild(heading); card.appendChild(description);
    // Chỉ hiện phòng nếu phòng có trong dữ liệu và thuộc đúng tòa đã chọn.
    const rooms = Array.isArray(window.UED_ASTAR_ROOMS) ? window.UED_ASTAR_ROOMS : [];
    const room = rooms.find(r => r.id === roomId && r.building === current.place.room);
    if (room) {
      const roomTitle = document.createElement('strong');
      roomTitle.textContent = room.name;
      const roomLocation = document.createElement('p');
      roomLocation.textContent = [room.floorLabel, room.position].filter(Boolean).join(' · ');
      card.appendChild(roomTitle); card.appendChild(roomLocation);
    }
    if (Number.isFinite(current.place.x) && Number.isFinite(current.place.y)) {
      const routeLink = document.createElement('a');
      routeLink.href = 'chi-duong.html?toa=' + encodeURIComponent(current.place.id);
      if (room) routeLink.href += '&phong=' + encodeURIComponent(room.id);
      routeLink.textContent = 'Xem chỉ đường đến tòa →'; routeLink.style.marginRight = '1rem';
      card.appendChild(routeLink);
    }
    if (current.place.room) {
      const link = document.createElement('a');
      link.href = 'tra-cuu-phong.html?toa=' + encodeURIComponent(current.place.room);
      link.textContent = 'Xem phòng và ảnh đã khảo sát →';
      card.appendChild(link);
    } else {
      const note = document.createElement('p'); note.textContent = 'Chưa có danh sách phòng khảo sát cho tòa này.';
      card.appendChild(note);
    }
  }

  function selectGate(id) {
    const current = gateControls.get(id);
    if (!current) return;
    selected = id;
    for (const control of controls.values()) {
      control.pin.classList.toggle('is-active', false); control.entry.classList.toggle('is-active', false);
      control.pin.setAttribute('aria-pressed', 'false'); control.entry.setAttribute('aria-pressed', 'false');
    }
    for (const [key, control] of gateControls) {
      control.pin.classList.toggle('is-active', key === id);
      control.pin.setAttribute('aria-pressed', String(key === id));
    }
    card.replaceChildren();
    const tag = document.createElement('span'); tag.className = 'campus-detail-code'; tag.textContent = current.gate.id;
    const heading = document.createElement('h3'); heading.textContent = current.gate.name;
    const description = document.createElement('p'); description.textContent = current.gate.detail + ' Vị trí trên hình chỉ mang tính tương đối.';
    const link = document.createElement('a'); link.href = 'assets/ban-do/' + current.gate.photo;
    link.target = '_blank'; link.rel = 'noopener'; link.textContent = 'Xem ảnh cổng →';
    card.appendChild(tag); card.appendChild(heading); card.appendChild(description); card.appendChild(link);
  }

  function filterPlaces() {
    const words = norm(search.value).split(' ').filter(Boolean);
    let found = 0;
    for (const control of controls.values()) {
      const haystack = norm([control.place.code, control.place.id, control.place.name, control.place.old, control.place.aliases].join(' '));
      const show = words.every(word => haystack.includes(word));
      control.entry.hidden = !show;
      control.pin.hidden = !show || !Number.isFinite(control.place.x) || !Number.isFinite(control.place.y);
      if (show) found++;
    }
    for (const control of gateControls.values()) control.pin.hidden = words.length > 0;
    count.textContent = found + ' tòa hoặc khu ký túc xá';
    empty.hidden = found > 0;
  }
  search.addEventListener('input', filterPlaces);
  filterPlaces();
  const params = new URLSearchParams(window.location.search);
  if (oldLookup && (params.has('dept_id') || params.has('loc_id'))) oldLookup.open = true;
  // Liên kết từ từng bước lộ trình có thể chọn sẵn tòa và phòng trên bản đồ.
  const aliases = {C4:'D', N1:'TX', N2:'KN', N3:'NT', TDTT:'C2'};
  const rawBuilding = (params.get('toa') || '').toUpperCase();
  const building = aliases[rawBuilding] || rawBuilding;
  if (building && controls.has(building)) {
    selectPlace(building, params.get('phong') || '');
    setTimeout(() => document.getElementById('campus-map-new')?.scrollIntoView?.({behavior:'smooth',block:'center'}), 0);
  }
}());
