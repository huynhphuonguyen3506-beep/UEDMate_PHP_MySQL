/* Thông tin KTX lấy qua PHP/MySQL; giá trống hiển thị chưa cập nhật. */
(async function () {
  'use strict';
  const U=window.UEDMate, UI=window.UEDUI, out=document.getElementById('dorm-list'), errorBox=document.getElementById('dorm-error');
  try {
    if(!U?.client)throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    UI.loading(out); const [rows,locations]=await Promise.all([UI.rows('dormitories'),UI.rows('locations','id,name')]);
    const E=U.escapeHtml, locs=UI.byId(locations), search=document.getElementById('dorm-search');
    const normalize=value=>String(value||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/đ/gi,'d').toLowerCase();
    // Ảnh khảo sát để trang vẫn hiện hình đúng khi CSDL cũ chưa có đường dẫn ảnh.
    const surveyImages={
      'thanh xuan':'assets/khao-sat/anh-51.webp',
      'ket noi':'assets/khao-sat/anh-52.webp',
      'nghia tinh':'assets/khao-sat/anh-53.webp'
    };
    function extraGuide(row){
      const value=String(row.registration_guide||'').trim();
      if(!value || value==='Xem thông báo tại https://ued.udn.vn/nguoi-hoc-new/ktx/')return '';
      return `<p class="text-small instruction mt-1 mb-0"><strong>Thông tin bổ sung:</strong> ${E(value)}</p>`;
    }
    function render(){
      const query=normalize(search.value.trim());
      const filtered=rows.filter(r=>normalize([r.area_name,r.room_type,r.amenities].join(' ')).includes(query));
      out.className=filtered.length?'grid grid-3':'';
      out.innerHTML=filtered.length?filtered.map(r=>`<article class="card info-card"><img class="card-image" src="${E(U.safeImageUrl(r.image_url||surveyImages[normalize(r.area_name)]))}" alt="Ảnh lối vào khu ${E(r.area_name)}"><span class="badge badge-yellow">KÝ TÚC XÁ</span><h3 class="mt-2">${E(r.area_name)}</h3><p class="meta-line"><strong>Loại phòng:</strong> ${E(r.room_type||'Chưa cập nhật')}</p><p class="meta-line"><strong>Mức phí:</strong> ${E(U.formatCurrency(r.price_per_month))}${r.price_per_month!=null?'/tháng':''}</p><p class="meta-line"><strong>Sức chứa:</strong> ${r.capacity==null?'Chưa cập nhật':`${E(r.capacity)} người/phòng`}</p><p class="meta-line"><strong>Tiện ích:</strong> ${E(r.amenities||'Chưa cập nhật')}</p><p class="meta-line"><strong>Địa điểm:</strong> ${E(locs.get(String(r.location_id))?.name||'Chưa cập nhật')}</p><div class="checklist-wrap"><strong>Hướng dẫn đăng ký</strong><p class="text-small instruction mb-0">Theo dõi bài thông báo trên Facebook Ký túc xá UED và mở đường link đăng ký trong bài khi đến đợt.</p>${extraGuide(r)}</div><div class="card-actions">${r.location_id?`<a class="btn btn-outline btn-sm" href="ban-do.html?loc_id=${encodeURIComponent(r.location_id)}">Xem vị trí</a>`:''}<a class="btn btn-ghost btn-sm" href="https://www.facebook.com/KTXUED" target="_blank" rel="noopener noreferrer">Facebook Ký túc xá ↗</a></div></article>`).join(''):UI.empty('Không tìm thấy khu ký túc xá phù hợp.');
      out.querySelectorAll('img').forEach(U.setImageFallback);
    }
    search.addEventListener('input',U.debounce(render,180));render();
  }catch(error){out.innerHTML='';UI.error(errorBox,error);}
}());
