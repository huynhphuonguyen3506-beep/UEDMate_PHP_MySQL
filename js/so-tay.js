/* Tìm nhanh thuật ngữ và lọc theo chủ đề. */
(async function(){
  'use strict';
  const U=window.UEDMate, UI=window.UEDUI, out=document.getElementById('term-list'), errorBox=document.getElementById('terms-error');
  try {
    if(!U?.client)throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    UI.loading(out);const terms=await UI.rows('academic_terms');const E=U.escapeHtml;
    const search=document.getElementById('term-search'), category=document.getElementById('term-category');
    const normalize=value=>String(value||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/đ/gi,'d').toLowerCase();
    const categories=[...new Set(terms.map(x=>x.category).filter(Boolean))].sort((a,b)=>a.localeCompare(b,'vi'));
    category.innerHTML='<option value="">Tất cả chủ đề</option>'+categories.map(x=>`<option value="${E(x)}">${E(x)}</option>`).join('');
    function render(){
      const query=normalize(search.value.trim());
      const result=terms.filter(t=>(!category.value||t.category===category.value)&&normalize([t.term,t.definition,t.example].join(' ')).includes(query));
      document.getElementById('term-count').textContent=`${result.length} thuật ngữ`;
      out.className=result.length?'grid grid-2':'';
      out.innerHTML=result.length?result.sort((a,b)=>String(a.term).localeCompare(String(b.term),'vi')).map(t=>`<article class="card term-card"><span class="badge badge-yellow">${E(t.category||'Học vụ')}</span><h3 class="mt-2">${E(t.term)}</h3><p class="instruction">${E(t.definition||'Chưa cập nhật')}</p>${t.example?`<p class="text-small muted instruction"><strong>Ví dụ:</strong> ${E(t.example)}</p>`:''}</article>`).join(''):UI.empty('Không tìm thấy thuật ngữ phù hợp.');
    }
    search.addEventListener('input',U.debounce(render,150));category.addEventListener('change',render);render();
  }catch(error){out.innerHTML='';UI.error(errorBox,error);}
}());
