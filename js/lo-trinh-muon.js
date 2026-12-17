/* Các bước nhập học muộn; tiến độ lưu theo tài khoản qua PHP/MySQL. */
(async function () {
  'use strict';
  const U = window.UEDMate;
  const UI = window.UEDUI;
  const list = document.getElementById('late-list');
  const errorBox = document.getElementById('late-error');
  const login = document.getElementById('late-login');
  const count = document.getElementById('late-progress-count');
  const progressText = document.getElementById('late-progress-text');
  const routeTitle = 'Hướng dẫn sinh viên nhập học muộn';
  const loginUrl = 'dang-nhap.html?next=lo-trinh-muon.html';
  const E = U?.escapeHtml || (value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])));

  // Có nội dung dự phòng để vẫn đọc được lộ trình khi chưa nhập SQL.
  const fallback = [
    ['Nộp học phí trước khi đến trường', 'Đăng nhập QLHT, kiểm tra thông tin và nộp học phí qua mã QR trước khi đến trường. Lưu lại thông tin giao dịch để đối chiếu khi cần.', [], 'Nộp học phí trực tuyến trước; đến Phòng Tài chính để ký xác nhận.'],
    ['Nhận phiếu nhập học', 'Đến Phòng Công tác Sinh viên để nhận phiếu nhập học.', [], 'Giữ phiếu nhập học để tiếp tục xin chữ ký ở các nơi.'],
    ['Xin chữ ký tại Phòng Tài chính', 'Mang phiếu nhập học đến Phòng Kế hoạch – Tài chính để ký xác nhận sau khi đã nộp học phí qua QR.', ['Phiếu nhập học'], 'Tòa Khai Sáng (A), tầng 1.'],
    ['Quay lại Phòng Công tác Sinh viên để ký', 'Mang phiếu nhập học quay lại Phòng Công tác Sinh viên để ký.', ['Phiếu nhập học'], 'Sau đó có thể làm các việc ở Đoàn – Hội, làm thẻ và hỗ trợ ký túc xá theo bất kỳ thứ tự nào.'],
    ['Nộp lệ phí Đoàn và ký giấy', 'Đến Đoàn – Hội ở tòa Đoàn Kết (A6), nộp lệ phí Đoàn và ký giấy.', ['Sổ đoàn viên', 'Phiếu nhập học'], 'Nhớ mang sổ đoàn viên và giữ lại biên lai nộp lệ phí Đoàn.'],
    ['Làm thẻ sinh viên liên kết ngân hàng', 'Đến Phòng Công tác Sinh viên để làm thẻ sinh viên liên kết với ngân hàng.', ['Phiếu nhập học'], 'Thực hiện cùng nhóm việc linh hoạt, có thể làm trước hoặc sau bước Đoàn – Hội.'],
    ['Liên hệ hỗ trợ ký túc xá nếu ở nội trú', 'Nếu ở nội trú, liên hệ bộ phận hỗ trợ ký túc xá để hoàn tất thủ tục liên quan. Nếu không ở nội trú, bỏ qua mục này.', ['Phiếu nhập học'], 'Vị trí tòa và phòng của bộ phận hỗ trợ ký túc xá đang được cập nhật.'],
    ['Đến văn phòng khoa của mình để ký', 'Sau khi hoàn thành các việc liên quan ở trên, đến văn phòng khoa của mình để ký phiếu nhập học. Chọn đúng khoa để xem tòa và phòng đã khảo sát.', ['Phiếu nhập học'], 'Giữ lại phiếu nhập học và biên lai nộp lệ phí Đoàn sau khi hoàn tất.']
  ].map((row, index) => ({step_number:index + 1, title:row[0], instructions:row[1], required_documents:row[2], note:row[3]}));

  // Vị trí khảo sát hiện có; D và C4 là cùng một tòa Sắc Màu.
  const faculties = [
    {id:'toan-tin', name:'Toán – Tin', building:'A5', room:'p-A5-VP-TOAN-TIN', address:'Tầng 2, giảng đường Khuê Văn (A5)'},
    {id:'tieu-hoc', name:'Giáo dục Tiểu học – Mầm non', building:'A5', room:'p-A5-VP-GDTH-MN', address:'Tầng 2, giảng đường Khuê Văn (A5)'},
    {id:'su-dia', name:'Sử – Địa – Chính trị', building:'A5', room:'p-A5-VP-SU-DIA-CT', address:'Phòng 204, tầng 2, giảng đường Khuê Văn (A5)'},
    {id:'ngu-van', name:'Ngữ văn – Truyền thông', building:'A5', room:'p-A5-VP-NGU-VAN-TT', address:'Tầng 2, giảng đường Khuê Văn (A5)'},
    {id:'ly-hoa', name:'Lý – Hóa', building:'B3', room:'p-B3-106', address:'Phòng 106, tầng 1, giảng đường Khám Phá (B3)'},
    {id:'sinh-nong', name:'Sinh – Nông nghiệp – Môi trường', building:'B2', room:'p-B2-VP-SINH-NN-MT', address:'Tầng 1, tòa Sáng Tạo (B2)'},
    {id:'tam-ly', name:'Tâm lý – Giáo dục – Công tác xã hội', building:'C3', room:'p-C3-103', address:'Phòng 103, tầng 1, tòa Cân Bằng (C3)'},
    {id:'nghe-thuat', name:'Giáo dục Nghệ thuật và Thể chất', building:'D', room:'p-C4-VP-KHOA', address:'Tầng 1, giảng đường Sắc Màu (D / C4)'}
  ];
  const places = {
    2:{address:'Phòng 102, tầng 1 · Tòa Khai Trí (A2)', building:'A2', room:'p-A2-102'},
    3:{address:'Tầng 1 · Tòa Khai Sáng (A)', building:'A', room:'p-KS-KHTC-T1'},
    4:{address:'Phòng 102, tầng 1 · Tòa Khai Trí (A2)', building:'A2', room:'p-A2-102'},
    5:{address:'Văn phòng Đoàn – Hội, tầng 1 · Giảng đường Đoàn Kết (A6)', building:'A6', room:'p-A6-DOAN-HOI'},
    6:{address:'Phòng 102, tầng 1 · Tòa Khai Trí (A2)', building:'A2', room:'p-A2-102'}
  };
  let user = null, steps = fallback, availableForSaving = false, selectedFaculty = '';
  const states = new Map();
  const queues = new Map();
  const key = step => String(step.id ?? 'offline-' + step.step_number);
  const getState = step => states.get(key(step)) || {status:'not_started', checked_docs:{}};
  const findStep = n => steps.find(s => Number(s.step_number) === n);
  const mapHref = place => 'ban-do.html?toa=' + encodeURIComponent(place.building) + '&phong=' + encodeURIComponent(place.room);

  function message(text) {
    if (U?.showMessage) U.showMessage(errorBox, text, 'error');
    else {errorBox.hidden = false; errorBox.textContent = text;}
  }
  function persist(step) {
    if (!user || !availableForSaving || !step.id) return;
    const id = key(step), state = getState(step);
    const snapshot = {student_id:user.id, step_id:step.id, status:state.status, checked_docs:{...state.checked_docs}};
    const next = (queues.get(id) || Promise.resolve()).catch(() => {}).then(async () => {
      const result = await U.client.from('student_progress').upsert(snapshot, {onConflict:'student_id,step_id'});
      if (result.error) throw result.error;
    });
    queues.set(id, next);
    next.catch(error => message('Chưa lưu được tiến độ: ' + (error.message || 'vui lòng thử lại.')));
  }
  function residence() {
    const step = findStep(7);
    const checks = step ? getState(step).checked_docs : {};
    return checks.o_noi_tru === true ? 'yes' : checks.khong_o_noi_tru === true ? 'no' : '';
  }
  function updateProgress() {
    login.href = loginUrl;
    login.hidden = Boolean(user);
    if (!user) {
      count.textContent = '—';
      progressText.textContent = 'Đăng nhập để đánh dấu và lưu tiến độ của bạn.';
      return;
    }
    if (!availableForSaving) {
      count.textContent = '—';
      progressText.textContent = 'Hiện chưa lưu được tiến độ. Vẫn có thể xem các bước bên dưới.';
      return;
    }
    const choice = residence();
    const applicable = steps.filter(s => Number(s.step_number) !== 7 || choice === 'yes');
    const done = applicable.filter(s => getState(s).status === 'completed').length;
    count.textContent = done + '/' + applicable.length;
    const choiceNote = choice === '' ? ' · Hãy chọn có hay không ở nội trú.' : choice === 'no' ? ' · Không tính bước KTX vì bạn không ở nội trú.' : '';
    progressText.textContent = (choice && done === applicable.length ? 'Đã hoàn thành tất cả các việc áp dụng.' : 'Đã hoàn thành ' + done + '/' + applicable.length + ' việc áp dụng.') + choiceNote;
  }
  function checkboxDocs(step, state) {
    const docs = Array.isArray(step.required_documents) ? step.required_documents.filter(d => typeof d === 'string') : [];
    if (!docs.length) return '';
    return '<div class="checklist-wrap"><strong>Giấy tờ cần mang</strong><ul class="checklist">' +
      docs.map((doc, index) => '<li><label><input type="checkbox" data-doc="' + index + '" ' +
        (state.checked_docs[doc] ? 'checked ' : '') + (!user || !availableForSaving ? 'disabled' : '') +
        '><span>' + E(doc) + '</span></label></li>').join('') + '</ul></div>';
  }
  function statusControl(step, state) {
    if (!user) return '<a class="btn btn-outline btn-sm" href="' + E(loginUrl) + '">Đăng nhập để lưu tiến độ</a>';
    if (!availableForSaving) return '<span class="late-unavailable">Chưa bật lưu tiến độ</span>';
    if (Number(step.step_number) === 7 && residence() !== 'yes') {
      return '<span class="late-unavailable">' + (residence() === 'no' ? 'Đã bỏ qua vì không ở nội trú.' : 'Chọn tình trạng nội trú để theo dõi bước này.') + '</span>';
    }
    return '<button type="button" data-toggle-status class="btn btn-sm ' + (state.status === 'completed' ? 'btn-outline' : 'btn-primary') + '">' +
      (state.status === 'completed' ? 'Bỏ đánh dấu hoàn thành' : 'Đánh dấu hoàn thành') + '</button>';
  }
  function specialLinks(number) {
    if (number === 1) return '<a class="btn btn-outline btn-sm" href="https://qlht.ued.udn.vn/" target="_blank" rel="noopener noreferrer">Mở QLHT ↗</a>' +
      '<a class="btn btn-outline btn-sm" href="https://khtc.ued.udn.vn/news/thong-bao/huong-dan-sinh-vien-nop-cac-khoan-nhap-hoc-qua-qrcode-60.html" target="_blank" rel="noopener noreferrer">Hướng dẫn nộp QR ↗</a>';
    if (number === 7) return '<a class="btn btn-outline btn-sm" href="ktx.html">Thông tin ký túc xá →</a>';
    const place = places[number];
    return place ? '<a class="btn btn-outline btn-sm" href="' + E(mapHref(place)) + '">Xem vị trí trên bản đồ →</a>' : '';
  }
  function facultySelector() {
    const current = faculties.find(f => f.id === selectedFaculty);
    const options = faculties.map(f => '<option value="' + E(f.id) + '"' + (f.id === selectedFaculty ? ' selected' : '') + '>' + E(f.name) + '</option>').join('');
    return '<div class="late-faculty"><label for="late-faculty"><strong>Chọn khoa của bạn</strong></label>' +
      '<select id="late-faculty" data-faculty><option value="">Chọn khoa</option>' + options + '</select>' +
      (current ? '<span class="late-address">' + E(current.address) + '</span><a class="btn btn-outline btn-sm" href="' + E(mapHref(current)) + '">Xem vị trí khoa trên bản đồ →</a>' :
        '<span class="muted text-small">Chọn khoa để hiện tòa, phòng và nút mở bản đồ.</span>') + '</div>' +
      '<p class="late-inline-note text-small">Nếu khoa của bạn chưa có trong danh sách, liên hệ khoa để xác nhận nơi ký.</p>';
  }
  function residenceSelector() {
    const selected = residence();
    return '<div class="late-residence"><label for="late-residence"><strong>Bạn có ở nội trú không?</strong></label>' +
      '<select id="late-residence" data-residence><option value="">Chọn tình trạng nội trú</option>' +
      '<option value="yes"' + (selected === 'yes' ? ' selected' : '') + '>Có, tôi ở nội trú</option>' +
      '<option value="no"' + (selected === 'no' ? ' selected' : '') + '>Không ở nội trú</option></select></div>' +
      '<p class="late-inline-note text-small">Vị trí bộ phận hỗ trợ KTX: đang cập nhật.</p>';
  }
  function renderStep(number, marker) {
    const step = findStep(number);
    if (!step) return '';
    const state = getState(step), place = places[number];
    const status = state.status === 'completed' ? 'Đã hoàn thành' : state.status === 'in_progress' ? 'Đang thực hiện' : 'Chưa bắt đầu';
    const badge = state.status === 'completed' ? 'badge-success' : state.status === 'in_progress' ? 'badge-yellow' : 'badge-muted';
    return '<article class="card step-card ' + (state.status === 'completed' ? 'is-completed' : '') + '" data-step-number="' + number + '">' +
      '<span class="late-step-number">' + E(marker) + '</span><div class="step-content"><div class="card-top"><h3>' + E(step.title) + '</h3>' +
      (user && availableForSaving ? '<span class="badge ' + badge + '">' + status + '</span>' : '') + '</div>' +
      '<p class="instruction">' + E(step.instructions || '') + '</p>' + (place ? '<p class="late-address">' + E(place.address) + '</p>' : '') +
      checkboxDocs(step, state) + (step.note ? '<p class="late-inline-note text-small"><strong>Lưu ý:</strong> ' + E(step.note) + '</p>' : '') +
      (number === 7 ? residenceSelector() : '') + (number === 8 ? facultySelector() : '') +
      '<div class="late-actions">' + statusControl(step, state) + specialLinks(number) + '</div></div></article>';
  }
  function render() {
    updateProgress();
    list.innerHTML = '<section class="late-group"><div><p class="eyebrow">TRƯỚC KHI ĐẾN TRƯỜNG</p><h2>Thanh toán học phí</h2></div>' + renderStep(1, '0') + '</section>' +
      '<section class="late-group"><div><p class="eyebrow">LÀM LẦN LƯỢT</p><h2>Nhận phiếu và xin chữ ký</h2><p class="muted">Thực hiện 3 bước theo đúng thứ tự.</p></div>' +
        renderStep(2, '1') + renderStep(3, '2') + renderStep(4, '3') + '</section>' +
      '<section class="late-group"><div><p class="eyebrow">THỨ TỰ LINH HOẠT</p><h2>Các việc tiếp theo</h2><p class="muted">Ba việc này có thể làm theo thứ tự bất kỳ; mục ký túc xá chỉ dành cho sinh viên ở nội trú.</p></div>' +
        renderStep(5, 'A') + renderStep(6, 'B') + renderStep(7, 'C') + '</section>' +
      '<section class="late-group"><div><p class="eyebrow">CUỐI CÙNG</p><h2>Xin chữ ký tại khoa</h2><p class="muted">Sau khi hoàn thành các việc áp dụng ở trên, đến văn phòng khoa của bạn.</p></div>' + renderStep(8, '4') + '</section>';
  }
  list.addEventListener('change', event => {
    const target = event.target;
    if (target.matches('[data-faculty]')) {
      selectedFaculty = faculties.some(f => f.id === target.value) ? target.value : '';
      render();
      return;
    }
    const article = target.closest('[data-step-number]');
    const step = article && findStep(Number(article.dataset.stepNumber));
    if (!step) return;
    const old = getState(step);
    if (target.matches('[data-residence]')) {
      const value = ['yes', 'no'].includes(target.value) ? target.value : '';
      states.set(key(step), {status:old.status === 'completed' && value !== 'yes' ? 'not_started' : old.status,
        checked_docs:{...old.checked_docs, o_noi_tru:value === 'yes', khong_o_noi_tru:value === 'no'}});
      persist(step); render(); return;
    }
    if (!user || !availableForSaving || !target.matches('[data-doc]')) return;
    const docs = Array.isArray(step.required_documents) ? step.required_documents.filter(d => typeof d === 'string') : [];
    const doc = docs[Number(target.dataset.doc)];
    if (typeof doc !== 'string') return;
    states.set(key(step), {status:old.status === 'completed' && !target.checked ? 'in_progress' : old.status === 'not_started' ? 'in_progress' : old.status,
      checked_docs:{...old.checked_docs, [doc]:target.checked}});
    persist(step); render();
  });
  list.addEventListener('click', event => {
    if (!event.target.closest('[data-toggle-status]') || !user || !availableForSaving) return;
    const article = event.target.closest('[data-step-number]');
    const step = article && findStep(Number(article.dataset.stepNumber));
    if (!step || (Number(step.step_number) === 7 && residence() !== 'yes')) return;
    const old = getState(step);
    states.set(key(step), {status:old.status === 'completed' ? 'in_progress' : 'completed', checked_docs:{...old.checked_docs}});
    persist(step); render();
  });

  try {
    if (!U?.client || !UI?.rows) throw new Error('Chưa kết nối máy chủ.');
    const session = await U.client.auth.getSession();
    if (session.error) throw session.error;
    user = session.data?.session?.user || null;
    const [procedures, allSteps, progress] = await Promise.all([
      UI.rows('procedures'), UI.rows('procedure_steps'),
      user ? U.client.from('student_progress').select('step_id,status,checked_docs').eq('student_id', user.id) : Promise.resolve({data:[], error:null})
    ]);
    if (progress.error) throw progress.error;
    const procedure = procedures.find(p => p.title === routeTitle);
    const stored = allSteps.filter(s => String(s.procedure_id) === String(procedure?.id) && Number(s.step_number) >= 1 && Number(s.step_number) <= 8);
    if (!procedure || stored.length !== 8 || new Set(stored.map(s => Number(s.step_number))).size !== 8) {
      message('Quản trị viên cần nhập tệp database/Cap_nhat_nhap_hoc_muon.sql để bật lưu tiến độ. Nội dung hướng dẫn vẫn hiển thị bên dưới.');
    } else {
      steps = stored.sort((a,b) => Number(a.step_number) - Number(b.step_number));
      availableForSaving = true;
      (progress.data || []).forEach(row => states.set(String(row.step_id), {status:row.status, checked_docs:row.checked_docs && typeof row.checked_docs === 'object' && !Array.isArray(row.checked_docs) ? row.checked_docs : {}}));
    }
  } catch (error) {
    message('Chưa kết nối được dữ liệu để lưu tiến độ. Vẫn có thể xem hướng dẫn và mở bản đồ bên dưới.');
  }
  render();
}());

