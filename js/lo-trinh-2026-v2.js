/* UEDMate: lộ trình 2026 v2; trạng thái được lưu theo từng tài khoản. */
(async function () {
  'use strict';
  const U = window.UEDMate;
  const UI = window.UEDUI;
  const container = document.getElementById('route-list');
  const errorBox = document.getElementById('route-error');
  const filter = document.getElementById('procedure-filter');
  const title2026 = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

  // Các URL lấy từ thông báo nhập học năm 2026 và trang hỗ trợ của Trường.
  // Biểu mẫu và tài liệu có thể đóng sau thời hạn, vì vậy vẫn dẫn kèm nguồn gốc.
  const externalLinks = {
    1: [
      ['Mở hệ thống thí sinh của Bộ GD&ĐT', 'https://thisinh.thitotnghiepthpt.edu.vn/'],
      ['Xem thông báo nhập học 2026', 'https://ued.udn.vn/2026/08/17/huong-dan-nhap-hoc-khoa-tuyen-sinh-nam-2026/']
    ],
    2: [
      ['Xem hồ sơ trong thông báo của Trường', 'https://ued.udn.vn/2026/08/17/huong-dan-nhap-hoc-khoa-tuyen-sinh-nam-2026/']
    ],
    3: [
      ['Mở biểu mẫu kê khai BHYT 2026', 'https://forms.cloud.microsoft/pages/responsepage.aspx?id=n5FPHvNUjU6tT3tse72DiWuY8wdHm_ZHsGKRWV4SAT1UNTRJQlJDNU8wUFpFMzRLSFA4QVVKVEJPMS4u&route=shorturl'],
      ['Xem mục BHYT trong thông báo gốc', 'https://ued.udn.vn/2026/08/17/huong-dan-nhap-hoc-khoa-tuyen-sinh-nam-2026/']
    ],
    4: [
      ['Mở cổng nộp lệ phí nhập học', 'https://qlht.ued.udn.vn/noplephinhaphoc'],
      ['Xem hướng dẫn nộp phí bằng QR', 'https://khtc.ued.udn.vn/news/thong-bao/huong-dan-sinh-vien-nop-cac-khoan-nhap-hoc-qua-qrcode-60.html'],
      ['Xem bảng khoản thu năm 2026', '#muc-thu-2026']
    ],
    5: [
      ['Xem hướng dẫn cập nhật thông tin sinh viên', 'https://ued.udn.vn/2026/08/17/huong-dan-cap-nhat-thong-tin-sinh-vien-khoa-tuyen-sinh-2026/']
    ],
    6: [
      ['Mở thư mục tải mẫu thẻ sinh viên', 'https://drive.google.com/drive/folders/1bo77DeQKUgK-VZbtD1mXLHMBHdlnlcAA?usp=sharing'],
      ['Xem hướng dẫn làm thẻ của Trường', 'https://ued.udn.vn/2026/08/13/mau-ke-khai-thong-tin-ca-nhan-dang-ky-lam-the-sinh-vien-tich-hop-lien-ket-ngan-hang-viettinbank/']
    ],
    7: [
      ['Xem bản đồ trường', 'ban-do.html'],
      ['Xem lịch nhập học 2026', '#lich-nhap-hoc-tieu-de'],
      ['Xem lộ trình nhập học muộn', 'lo-trinh-muon.html']
    ],
    8: [
      ['Mở QLHT', 'https://qlht.ued.udn.vn/'],
      ['Mở LMS sinh hoạt công dân', 'https://lms.ued.udn.vn/'],
      ['Xem hướng dẫn LMS', 'https://ued.udn.vn/wp-content/uploads/2026/08/Huong-dan-su-dung-he-thong-sinh-hoat-cong-dan.pdf']
    ]
  };
  const extraNotes = {
    2: 'Trường chuẩn bị túi hồ sơ. Dự phòng thêm 03 bản photo công chứng cho các giấy tờ từ bằng tốt nghiệp đến CCCD; trường không giải quyết rút, mượn, trả hồ sơ trong thời gian nhập học và hậu kiểm.',
    3: 'Biểu mẫu là liên kết trường công bố cho khóa 2026; có thể đã đóng hoặc yêu cầu đăng nhập. Kê khai BHYT trước nhập học theo thông báo của Trường.',
    4: 'Thông báo 2026 yêu cầu chuyển đúng số tiền đến đơn vị đồng trước ngày nộp hồ sơ một ngày. Chọn BIDV hoặc VietinBank, kiểm tra họ tên và tổng tiền trước khi chuyển.',
    5: 'Trường ghi dùng mã sinh viên hoặc số báo danh và mã bảo vệ. Đường dẫn trong thông báo 2026 hiện mở cổng nộp lệ phí, nên hãy xem tài liệu hướng dẫn của Trường và liên hệ Trường nếu chưa rõ cổng cập nhật thông tin.',
    6: 'Mẫu năm 2026 được tải qua thư mục mà Trường dẫn tới. Điền mẫu thỏa thuận mở tài khoản, in ra và nộp tại bộ phận làm thẻ khi nhập học trực tiếp.',
    7: 'Đợt 2026 diễn ra tại tòa Đoàn Kết (A6). Nếu đến muộn, xem lộ trình nhập học muộn để biết các phòng cần đến và vị trí từng tòa.',
    8: 'Về khoa nhận thời khóa biểu và thông tin lớp sinh hoạt. Theo dõi kế hoạch sinh hoạt công dân đầu khóa bắt buộc của Trường.'
  };

  try {
    if (!U?.auth) throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    const sessionResult = await U.client.auth.getSession();
    if (sessionResult.error) throw sessionResult.error;
    const user = sessionResult.data?.session?.user || null;
    const loginUrl = 'dang-nhap.html?next=' + encodeURIComponent('lo-trinh.html' + location.search);
    const loginLink = document.getElementById('route-login');
    loginLink.href = loginUrl;
    loginLink.hidden = Boolean(user);

    const [allProcedures, steps, departments, progressResult, procedureImages] = await Promise.all([
      UI.rows('procedures'), UI.rows('procedure_steps'), UI.rows('departments', 'id,name,location_id'),
      user ? U.client.from('student_progress').select('step_id,status,checked_docs').eq('student_id', user.id) : Promise.resolve({data: [], error: null}),
      UI.rows('procedure_images')
    ]);
    if (progressResult.error) throw progressResult.error;
    // Chỉ đưa quy trình 2026 lên màn hình; các quy trình khác vẫn được giữ trong CSDL.
    const procedures = allProcedures.filter(p => p.title === title2026);
    const E = U.escapeHtml;
    const deptMap = UI.byId(departments);
    const procMap = UI.byId(procedures);
    const stepMap = UI.byId(steps);
    const states = new Map();
    const queues = new Map();
    (progressResult.data || []).forEach(row => states.set(String(row.step_id), {
      status: row.status,
      checked_docs: row.checked_docs && typeof row.checked_docs === 'object' && !Array.isArray(row.checked_docs) ? row.checked_docs : {}
    }));
    const validSteps = steps.filter(s => procMap.has(String(s.procedure_id))).sort((a, b) => (a.step_number || 0) - (b.step_number || 0));
    filter.innerHTML = '<option value="">Lộ trình 2026</option>';
    const getState = id => states.get(String(id)) || {status: 'not_started', checked_docs: {}};

    function updateSummary() {
      document.getElementById('progress-track').hidden = !user;
      if (!user) {
        document.getElementById('progress-percent').textContent = '—';
        document.getElementById('progress-text').textContent = 'Xem các bước tự do; đăng nhập để lưu checklist và theo dõi tiến độ.';
        return;
      }
      const done = validSteps.filter(s => getState(s.id).status === 'completed').length;
      const percent = validSteps.length ? Math.round(done / validSteps.length * 100) : 0;
      document.getElementById('progress-percent').textContent = `${percent}%`;
      document.getElementById('progress-text').textContent = `Đã hoàn thành ${done}/${validSteps.length} mục của lộ trình 2026`;
      document.getElementById('progress-bar').style.width = `${percent}%`;
      document.getElementById('progress-track').setAttribute('aria-valuenow', String(percent));
    }
    function showSaveError(error) { U.showMessage(errorBox, `Chưa lưu được thay đổi: ${error.message}. Vui lòng thử lại.`, 'error'); }
    function persist(stepId) {
      if (!user) return;
      const id = String(stepId), current = getState(id);
      const snapshot = {student_id: user.id, step_id: stepMap.get(id).id, status: current.status, checked_docs: {...current.checked_docs}};
      const previous = queues.get(id) || Promise.resolve();
      const next = previous.catch(() => {}).then(async () => {
        const {error} = await U.client.from('student_progress').upsert(snapshot, {onConflict: 'student_id,step_id'});
        if (error) throw error;
      });
      queues.set(id, next);
      next.catch(showSaveError);
    }
    function renderLink([label, href]) {
      const newTab = href.startsWith('https://') ? ' target="_blank" rel="noopener noreferrer"' : '';
      return `<a class="btn btn-outline btn-sm" href="${E(href)}"${newTab}>${E(label)}${newTab ? ' ↗' : ''}</a>`;
    }
    function renderStep(step) {
      const state = getState(step.id), dept = deptMap.get(String(step.department_id));
      const docs = Array.isArray(step.required_documents) ? step.required_documents.filter(x => typeof x === 'string') : [];
      const number = Number(step.step_number);
      const displayNumber = number <= 3 ? ['A', 'B', 'C'][number - 1] : number - 3;
      const label = state.status === 'completed' ? 'Đã hoàn thành' : state.status === 'in_progress' ? 'Đang thực hiện' : 'Chưa bắt đầu';
      const badge = state.status === 'completed' ? 'badge-success' : state.status === 'in_progress' ? 'badge-yellow' : 'badge-muted';
      const mapLink = dept ? `<a class="btn btn-outline btn-sm" href="ban-do.html?dept_id=${encodeURIComponent(dept.id)}">Xem vị trí trên bản đồ</a>` : '';
      const action = user ? `<button type="button" data-toggle-status class="btn ${state.status === 'completed' ? 'btn-outline' : 'btn-primary'} btn-sm">${state.status === 'completed' ? 'Bỏ đánh dấu hoàn thành' : 'Đánh dấu hoàn thành mục'}</button>` : `<a class="btn btn-outline btn-sm" href="${E(loginUrl)}">Đăng nhập để lưu tiến độ</a>`;
      const links = (externalLinks[number] || []).map(renderLink).join('');
      const note = extraNotes[number] ? `<p class="text-small muted mt-2 mb-0"><strong>Lưu ý:</strong> ${E(extraNotes[number])}</p>` : '';
      return `<article class="card step-card ${state.status === 'completed' ? 'is-completed' : ''}" data-step="${E(step.id)}"><span class="step-number">${E(displayNumber || '•')}</span><div class="step-content"><div class="card-top"><div><h3>${E(step.title || 'Mục chưa đặt tên')}</h3>${dept ? `<p class="location-label">Phụ trách: ${E(dept.name)}</p>` : ''}</div>${user ? `<span class="badge ${badge}">${label}</span>` : ''}</div><p class="instruction">${E(step.instructions || 'Chưa có hướng dẫn.')}</p>${step.image_url ? `<img class="detail-image" src="${E(U.safeImageUrl(step.image_url))}" alt="Ảnh minh họa ${E(step.title)}">` : ''}${docs.length ? `<div class="checklist-wrap"><strong>Checklist giấy tờ</strong><ul class="checklist">${docs.map((doc, index) => `<li><label><input type="checkbox" data-document-index="${index}" ${state.checked_docs[doc] === true ? 'checked' : ''} ${user ? '' : 'disabled'}><span>${E(doc)}</span></label></li>`).join('')}</ul></div>` : ''}${note || (step.note ? `<p class="text-small muted mt-2 mb-0"><strong>Lưu ý:</strong> ${E(step.note)}</p>` : '')}${links ? `<div class="route-step-links">${links}</div>` : ''}<div class="card-actions">${action}${mapLink}</div></div></article>`;
    }
    function render() {
      updateSummary();
      if (!procedures.length) {
        container.innerHTML = UI.empty('Lộ trình nhập học 2026 chưa có dữ liệu. Vui lòng liên hệ quản trị viên để cập nhật.');
        return;
      }
      const p = procedures[0];
      const album = procedureImages.filter(image => String(image.procedure_id) === String(p.id));
      const gallery = p.image_url || album.length ? `<div class="gallery mb-2">${p.image_url ? `<img src="${E(U.safeImageUrl(p.image_url))}" alt="Ảnh quy trình ${E(p.title)}">` : ''}${album.map(image => `<img src="${E(U.safeImageUrl(image.image_url))}" alt="${E(image.caption || p.title)}">`).join('')}</div>` : '';
      const prep = validSteps.filter(s => Number(s.step_number) >= 1 && Number(s.step_number) <= 3);
      const main = validSteps.filter(s => Number(s.step_number) >= 4 && Number(s.step_number) <= 8);
      const extras = validSteps.filter(s => Number(s.step_number) > 8);
      container.innerHTML = `${gallery}<section><div class="section-title"><div><p class="eyebrow">CHUẨN BỊ TRƯỚC NHẬP HỌC</p><h2>Các việc cần chuẩn bị</h2><p class="muted mb-0">Xác nhận nhập học, chuẩn bị hồ sơ và kê khai BHYT theo thông báo năm 2026.</p></div></div><div class="step-list">${prep.length ? prep.map(renderStep).join('') : UI.empty('Chưa cập nhật các mục chuẩn bị.')}</div></section><section class="route-subhead"><div class="section-title"><div><p class="eyebrow">TRÌNH TỰ THEO THÔNG BÁO CỦA TRƯỜNG</p><h2>5 bước nhập học</h2><p class="muted mb-0">Từ nộp các khoản nhập học đến nhận thông tin tại khoa.</p></div></div><div class="step-list">${main.length ? main.map(renderStep).join('') : UI.empty('Chưa cập nhật các bước nhập học.')}</div></section>${extras.length ? `<section class="route-subhead"><h2>Nội dung bổ sung</h2><div class="step-list">${extras.map(renderStep).join('')}</div></section>` : ''}`;
    }
    filter.addEventListener('change', render);
    container.addEventListener('change', event => {
      if (!user) return;
      const input = event.target.closest('[data-document-index]');
      if (!input) return;
      const article = input.closest('[data-step]'), id = article.dataset.step, step = stepMap.get(id), docs = step?.required_documents;
      const doc = Array.isArray(docs) ? docs.filter(x => typeof x === 'string')[Number(input.dataset.documentIndex)] : undefined;
      if (typeof doc !== 'string') return;
      const old = getState(id), checked = {...old.checked_docs, [doc]: input.checked};
      states.set(id, {status: old.status === 'completed' && !input.checked ? 'in_progress' : old.status === 'not_started' ? 'in_progress' : old.status, checked_docs: checked});
      persist(id);
      render();
    });
    container.addEventListener('click', event => {
      if (!user || !event.target.closest('[data-toggle-status]')) return;
      const id = event.target.closest('[data-step]').dataset.step, old = getState(id);
      states.set(id, {status: old.status === 'completed' ? 'in_progress' : 'completed', checked_docs: {...old.checked_docs}});
      persist(id);
      render();
    });
    render();
  } catch (error) {
    container.innerHTML = '';
    UI.error(errorBox, error);
  }
}());
