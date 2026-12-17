/* Tra cứu phòng ban, lọc tòa nhà và xem album ảnh. */
(async function () {
  'use strict';
  const U=window.UEDMate, UI=window.UEDUI, out=document.getElementById('department-list'), errorBox=document.getElementById('department-error');
  try {
    if(!U?.client) throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    UI.loading(out);
    const [departments,locations,images]=await Promise.all([UI.rows('departments'),UI.rows('locations'),UI.rows('department_images')]);
    const E=U.escapeHtml, locs=UI.byId(locations), depMap=UI.byId(departments);
    // Chỉ biến URL http(s) thành liên kết; phần chữ và thuộc tính đều được escape.
    function contactLinks(value){
      const input=String(value||'Chưa cập nhật'), pattern=/https?:\/\/[^\s<>"']+/gi;
      let result='', last=0, match;
      const encodeText=s=>E(s).replace(/\r?\n/g,'<br>');
      while((match=pattern.exec(input))!==null){
        let url=match[0], tail='';
        while(url&&/[.,;!?)\]]$/.test(url)){tail=url.slice(-1)+tail;url=url.slice(0,-1);}
        result+=encodeText(input.slice(last,match.index));
        try{
          const parsed=new URL(url);
          if(!['http:','https:'].includes(parsed.protocol))throw new Error('URL');
          result+=`<a href="${E(parsed.href)}" target="_blank" rel="noopener noreferrer">${E(url)}</a>`;
        }catch(_){result+=E(url);}
        result+=E(tail);last=pattern.lastIndex;
      }
      return result+encodeText(input.slice(last));
    }
    function facebookUrl(value){
      const urls=String(value||'').match(/https?:\/\/[^\s<>"']+/gi)||[];
      for(const candidate of urls){
        const clean=candidate.replace(/[.,;!?)\]]+$/,'');
        try{
          const u=new URL(clean), host=u.hostname.toLowerCase();
          if(['http:','https:'].includes(u.protocol) && (host==='facebook.com'||host.endsWith('.facebook.com')))return u.href;
        }catch(_){}
      }
      return '';
    }
    const search=document.getElementById('dept-search'), filter=document.getElementById('location-filter');
    const normalize=value=>String(value||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/đ/gi,'d').toLowerCase().replace(/[^\p{L}\p{N}]+/gu,' ').trim();
    filter.innerHTML='<option value="">Tất cả khu vực</option>'+locations.filter(l=>departments.some(d=>String(d.location_id)===String(l.id))).sort((a,b)=>String(a.name).localeCompare(String(b.name),'vi')).map(l=>`<option value="${E(l.id)}">${E(l.name)}</option>`).join('');
    function render(){
      const query=normalize(search.value), terms=query.split(/\s+/).filter(Boolean), location=filter.value;
      const result=departments.filter(d=>{
        if(location&&String(d.location_id)!==location) return false;
        const loc=locs.get(String(d.location_id));
        const content=normalize([d.name,d.short_name,d.functions,d.contact_info,loc?.code,loc?.name,loc?.floor,loc?.description].join(' '));
        return terms.every(term=>content.includes(term)) || (terms.length===1&&content.replace(/\s+/g,'').includes(terms[0]));
      });
      document.getElementById('department-count').textContent=`${result.length} phòng ban`;
      out.className=result.length?'grid grid-3':'';
      out.innerHTML=result.length?result.map(d=>{
        const loc=locs.get(String(d.location_id)), facebook=facebookUrl(d.contact_info);
        return `<article class="card info-card card-hover"><img class="card-image" src="${E(U.safeImageUrl(d.image_url))}" alt="Ảnh ${E(d.name)}"><span class="badge badge-yellow">${E(d.short_name||'Phòng ban')}</span><h3 class="mt-2">${E(d.name)}</h3><p class="muted">${E(d.functions||'Chưa cập nhật chức năng.')}</p><p class="meta-line"><strong>Vị trí:</strong> ${E([loc?.code,loc?.name,loc?.floor].filter(Boolean).join(' · ')||'Chưa cập nhật')}</p><div class="card-actions"><button class="btn btn-primary btn-sm" type="button" data-department="${E(d.id)}">Xem chi tiết</button>${d.location_id?`<a class="btn btn-outline btn-sm" href="ban-do.html?dept_id=${encodeURIComponent(d.id)}">Xem bản đồ</a>`:''}${facebook?`<a class="btn btn-outline btn-sm" href="${E(facebook)}" target="_blank" rel="noopener noreferrer">Facebook ↗</a>`:''}</div></article>`;
      }).join(''):UI.empty('Không tìm thấy phòng ban phù hợp.');
    }
    out.addEventListener('click',event=>{
      const button=event.target.closest('[data-department]'); if(!button)return;
      const d=depMap.get(button.dataset.department); if(!d)return;
      const loc=locs.get(String(d.location_id)), album=images.filter(i=>String(i.department_id)===String(d.id));
      document.getElementById('department-dialog-title').textContent=d.name||'Thông tin phòng ban';
      document.getElementById('department-detail').innerHTML=`<img class="detail-image" src="${E(U.safeImageUrl(d.image_url))}" alt="Ảnh ${E(d.name)}">${album.length?`<h3 class="mt-2">Hình ảnh nhận diện</h3><div class="gallery">${album.map(i=>`<img src="${E(U.safeImageUrl(i.image_url))}" alt="${E(i.caption||d.name)}" title="${E(i.caption||'')}">`).join('')}</div>`:''}<div class="stack-sm mt-2"><p class="mb-0 instruction"><strong>Chức năng: </strong>${E(d.functions||'Chưa cập nhật')}</p><p class="mb-0"><strong>Vị trí: </strong>${E([loc?.code,loc?.name,loc?.floor].filter(Boolean).join(' · ')||'Chưa cập nhật')}</p>${loc?.description?`<p class="mb-0 instruction">${E(loc.description)}</p>`:''}<p class="mb-0"><strong>Giờ làm việc: </strong>${E(d.working_hours||'Chưa cập nhật')}</p><p class="mb-0 instruction" style="overflow-wrap:anywhere"><strong>Liên hệ: </strong>${contactLinks(d.contact_info)}</p>${d.location_id?`<a class="btn btn-outline btn-sm" href="ban-do.html?dept_id=${encodeURIComponent(d.id)}">Xem vị trí trên bản đồ →</a>`:''}</div>`;
      document.getElementById('department-dialog').showModal();
    });
    document.querySelectorAll('[data-close-dialog]').forEach(b=>b.addEventListener('click',()=>document.getElementById('department-dialog').close()));
    search.addEventListener('input',U.debounce(render,180)); filter.addEventListener('change',render);render();
  } catch(error) {out.innerHTML='';UI.error(errorBox,error);}
}());
