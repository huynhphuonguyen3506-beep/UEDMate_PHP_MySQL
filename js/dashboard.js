/* Tổng quan cá nhân: dữ liệu riêng được PHP giới hạn theo tài khoản. */
(async function () {
  'use strict';
  const U=window.UEDMate, UI=window.UEDUI, out=document.getElementById('dashboard-content'), err=document.getElementById('dashboard-error');
  try {
    if(!U?.auth) throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    const current=await U.auth.requireAuth(); if(!current) return;
    const [steps,procedures,result]=await Promise.all([
      UI.rows('procedure_steps','id,title,procedure_id,step_number'), UI.rows('procedures','id,title,order_index'),
      U.client.from('student_progress').select('step_id,status').eq('student_id',current.user.id)
    ]);
    if(result.error) throw result.error;
    // Đồng bộ với trang Lộ trình: chỉ tính các mục nhập học 2026.
    // Quy trình cũ vẫn được giữ trong CSDL, không xóa tiến độ của người dùng.
    const visibleProcedures=procedures.filter(p=>p.title==='Nhập học khóa tuyển sinh 2026 (tham khảo)');
    const E=U.escapeHtml, procById=UI.byId(visibleProcedures), progress=new Map((result.data||[]).map(p=>[String(p.step_id),p]));
    const available=steps.filter(s=>procById.has(String(s.procedure_id))).sort((a,b)=>(a.step_number||0)-(b.step_number||0));
    const completed=available.filter(s=>progress.get(String(s.id))?.status==='completed').length;
    const inProgress=available.filter(s=>progress.get(String(s.id))?.status==='in_progress');
    const notStarted=available.filter(s=>!progress.has(String(s.id))||progress.get(String(s.id))?.status==='not_started');
    const percent=available.length?Math.round(completed/available.length*100):0;
    const reminders=[...inProgress,...notStarted].slice(0,5);
    const items=reminders.length?`<ul class="warning-list">${reminders.map(s=>`<li><strong>${E(s.title)}</strong> <span class="muted">· ${E(procById.get(String(s.procedure_id))?.title||'Quy trình')}</span> <span class="badge ${progress.get(String(s.id))?.status==='in_progress'?'badge-yellow':'badge-muted'}">${progress.get(String(s.id))?.status==='in_progress'?'Đang làm':'Chưa bắt đầu'}</span></li>`).join('')}</ul>`:'<p class="muted mb-0">Không có bước còn dang dở.</p>';
    out.innerHTML=`<div class="flex flex-wrap justify-between align-center mb-2"><div><p class="eyebrow">KHÔNG GIAN CỦA BẠN</p><h2 class="profile-welcome mb-1">Xin chào, ${E(current.profile.full_name||current.user.email||'bạn')}!</h2><p class="muted mb-0">${E(current.profile.faculty||'Chưa cập nhật khoa')} · ${E(current.profile.course_year||'Chưa cập nhật khóa')}</p></div><span class="badge badge-yellow">${current.profile.role==='admin'?'Quản trị viên':'Sinh viên'}</span></div><div class="grid grid-3 section-spacer"><div class="card"><div class="stat-label">Đã hoàn thành</div><div class="stat-value">${completed}/${available.length}</div><div class="muted text-small">mục trong lộ trình 2026</div></div><div class="card"><div class="stat-label">Còn dang dở</div><div class="stat-value">${inProgress.length}</div><div class="muted text-small">mục đang thực hiện</div></div><div class="card"><div class="stat-label">Tiến độ lộ trình 2026</div><div class="stat-value">${percent}%</div><div class="progress" role="progressbar" aria-label="Tiến độ lộ trình 2026" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${percent}"><div class="progress-bar" style="width:${percent}%"></div></div></div></div><div class="detail-grid section-spacer"><section class="card"><div class="section-title"><h2>Nhắc nhở của bạn</h2><span class="badge badge-yellow">${inProgress.length+notStarted.length} mục còn lại</span></div>${items}<a class="btn btn-outline btn-sm mt-2" href="lo-trinh.html">Xem toàn bộ lộ trình →</a></section><section class="card"><div class="section-title"><h2>Truy cập nhanh</h2></div><div class="action-list"><a href="lo-trinh-muon.html">Lộ trình nhập học muộn <span>→</span></a><a href="phong-ban.html">Tra cứu phòng ban <span>→</span></a><a href="ban-do.html">Bản đồ khuôn viên <span>→</span></a><a href="ktx.html">Thông tin ký túc xá <span>→</span></a><a href="tinh-gpa.html">Công cụ tính GPA <span>→</span></a>${current.profile.role==='admin'?'<a href="admin.html">Quản trị nội dung <span>→</span></a>':''}</div></section></div>`;
  } catch(error) { out.innerHTML=''; UI.error(err,error); }
}());
