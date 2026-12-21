/* Trang quản trị: CRUD dữ liệu, quyền được kiểm tra trên máy chủ PHP. */
(async function(){
  'use strict';
  const U=window.UEDMate, UI=window.UEDUI, errorBox=document.getElementById('admin-error');
  try{
    if(!U?.auth)throw new Error('Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.');
    const current=await U.auth.requireAuth({admin:true});if(!current)return;
    const E=U.escapeHtml;
    const schemas={
      locations:{label:'Địa điểm',columns:[['code','Mã'],['name','Tên'],['floor','Tầng']],fields:[
        ['code','Mã địa điểm','text',true],['name','Tên địa điểm','text',true],['floor','Tầng','text'],['description','Mô tả','textarea'],
        ['coord_x','Tọa độ X','number',false,{min:0,max:1200,step:'any'}],['coord_y','Tọa độ Y','number',false,{min:0,max:800,step:'any'}],['image_url','Ảnh địa điểm','image',false,{folder:'locations'}]]},
      departments:{label:'Phòng ban',columns:[['name','Tên phòng ban'],['short_name','Viết tắt'],['location_id','Địa điểm']],fields:[
        ['name','Tên phòng ban','text',true],['short_name','Tên viết tắt','text'],['location_id','Địa điểm','select',false,{source:'locations'}],
        ['functions','Chức năng, nhiệm vụ','textarea'],['working_hours','Giờ làm việc','text'],['contact_info','Thông tin liên hệ','textarea'],['image_url','Ảnh đại diện','image',false,{folder:'departments'}]]},
      procedures:{label:'Quy trình',columns:[['title','Tên quy trình'],['order_index','Thứ tự'],['description','Mô tả']],fields:[
        ['title','Tên quy trình','text',true],['description','Mô tả','textarea'],['order_index','Thứ tự hiển thị','number',true,{min:0,step:1,default:0}],['image_url','Ảnh quy trình','image',false,{folder:'procedures'}]]},
      procedure_steps:{label:'Bước thủ tục',columns:[['title','Tên bước'],['procedure_id','Quy trình'],['step_number','Thứ tự'],['department_id','Phòng ban']],fields:[
        ['procedure_id','Quy trình','select',true,{source:'procedures'}],['department_id','Phòng ban phụ trách','select',false,{source:'departments'}],
        ['step_number','Số thứ tự','number',true,{min:1,step:1,default:1}],['title','Tên bước','text',true],['instructions','Hướng dẫn','textarea'],
        ['required_documents','Giấy tờ cần chuẩn bị (mỗi dòng một giấy tờ)','documents'],['note','Lưu ý','textarea'],['image_url','Ảnh bước thủ tục','image',false,{folder:'steps'}]]},
      dormitories:{label:'Ký túc xá',columns:[['area_name','Khu'],['room_type','Loại phòng'],['price_per_month','Phí/tháng']],fields:[
        ['area_name','Tên khu KTX','text',true],['room_type','Loại phòng','text'],['price_per_month','Giá mỗi tháng (VNĐ)','number',false,{min:0,step:1}],
        ['capacity','Số người/phòng','number',false,{min:1,step:1}],['location_id','Địa điểm','select',false,{source:'locations'}],
        ['amenities','Tiện ích','textarea'],['registration_guide','Hướng dẫn đăng ký','textarea'],['image_url','Ảnh KTX','image',false,{folder:'dormitories'}]]},
      academic_terms:{label:'Thuật ngữ',columns:[['term','Thuật ngữ'],['category','Chủ đề'],['definition','Định nghĩa']],fields:[
        ['term','Thuật ngữ','text',true],['category','Chủ đề','text'],['definition','Định nghĩa','textarea',true],['example','Ví dụ','textarea']]},
      department_images:{label:'Ảnh phòng ban',columns:[['department_id','Phòng ban'],['caption','Chú thích'],['image_url','Ảnh']],fields:[
        ['department_id','Phòng ban','select',true,{source:'departments'}],['caption','Chú thích','text'],['image_url','Ảnh','image',true,{folder:'departments'}]]},
      procedure_images:{label:'Ảnh quy trình',columns:[['procedure_id','Quy trình'],['caption','Chú thích'],['image_url','Ảnh']],fields:[
        ['procedure_id','Quy trình','select',true,{source:'procedures'}],['caption','Chú thích','text'],['image_url','Ảnh','image',true,{folder:'procedures'}]]}
    };
    const tables=Object.keys(schemas), cache={}, tabs=document.getElementById('admin-tabs'), body=document.getElementById('admin-body');
    const dialog=document.getElementById('admin-dialog'), form=document.getElementById('admin-form'), fields=document.getElementById('admin-form-fields');
    const formError=document.getElementById('admin-form-error'), save=document.getElementById('admin-save'), mapArea=document.getElementById('admin-map-area');
    let selected='locations', editing=null, miniMap=null, miniMarker=null;
    async function loadAll(){
      const all=await Promise.all(tables.map(t=>UI.rows(t)));
      tables.forEach((t,i)=>{cache[t]=all[i];});
    }
    function itemLabel(source,id){
      const row=(cache[source]||[]).find(x=>String(x.id)===String(id));
      return row?(row.name||row.title||row.term||row.area_name||row.code||String(row.id)):'Chưa gắn';
    }
    function renderTabs(){tabs.innerHTML=tables.map(t=>`<button type="button" role="tab" aria-selected="${t===selected}" class="tab ${t===selected?'is-active':''}" data-tab="${E(t)}">${E(schemas[t].label)}</button>`).join('');}
    function cellValue(key,value){
      if(key==='location_id')return itemLabel('locations',value);
      if(key==='department_id')return itemLabel('departments',value);
      if(key==='procedure_id')return itemLabel('procedures',value);
      if(key==='price_per_month')return U.formatCurrency(value);
      if(key==='image_url')return value?'Đã có ảnh':'Chưa có ảnh';
      return value===null||value===undefined||value===''?'—':String(value);
    }
    function renderTable(){
      const schema=schemas[selected], rows=cache[selected]||[];
      document.getElementById('admin-title').textContent=`Quản lý ${schema.label.toLowerCase()}`;
      document.getElementById('admin-count').textContent=`${rows.length} bản ghi`;
      document.getElementById('admin-head').innerHTML=`<tr>${schema.columns.map(c=>`<th scope="col">${E(c[1])}</th>`).join('')}<th scope="col">Thao tác</th></tr>`;
      body.innerHTML=rows.length?rows.map(row=>`<tr>${schema.columns.map(([key])=>`<td>${E(cellValue(key,row[key]))}</td>`).join('')}<td class="actions"><button type="button" class="btn btn-ghost btn-sm" data-edit="${E(row.id)}">Sửa</button><button type="button" class="btn btn-ghost btn-sm" data-delete="${E(row.id)}">Xóa</button></td></tr>`).join(''):`<tr><td colspan="${schema.columns.length+1}">Chưa có dữ liệu.</td></tr>`;
      renderTabs();
    }
    function fieldHtml(field,row){
      const [key,label,type,required,options={}]=field;
      const raw=row?.[key]??options.default??'', val=type==='documents'&&Array.isArray(raw)?raw.join('\n'):String(raw);
      const full=['textarea','documents','image'].includes(type)?' full':'';
      const labelHtml=`<label for="field-${E(key)}">${E(label)}${required?' *':''}</label>`;
      if(type==='select'){
        const choices=(cache[options.source]||[]).map(item=>({id:item.id,label:item.name||item.title||item.term||item.area_name||item.code||item.id}));
        return `<div class="form-group${full}">${labelHtml}<select id="field-${E(key)}" name="${E(key)}" ${required?'required':''}><option value="">-- Chọn --</option>${choices.map(x=>`<option value="${E(x.id)}" ${String(x.id)===val?'selected':''}>${E(x.label)}</option>`).join('')}</select></div>`;
      }
      if(type==='textarea'||type==='documents')return `<div class="form-group${full}">${labelHtml}<textarea id="field-${E(key)}" name="${E(key)}" ${required?'required':''}>${E(val)}</textarea>${type==='documents'?'<p class="form-hint">Mỗi dòng là một mục trong checklist.</p>':''}</div>`;
      if(type==='image')return `<div class="form-group full">${labelHtml}<input id="field-${E(key)}" name="${E(key)}" type="text" value="${E(val)}" placeholder="URL ảnh công khai hoặc chọn tệp bên dưới"><input type="file" id="file-${E(key)}" accept="image/jpeg,image/png,image/webp,image/gif"><p class="form-hint">JPG, PNG, WebP hoặc GIF, tối đa 5 MB. Ảnh tải lên sẽ công khai.</p>${val?`<img class="image-preview" src="${E(U.safeImageUrl(val))}" alt="Ảnh hiện tại">`:''}</div>`;
      const attrs=type==='number'?`min="${E(options.min??'')}" max="${E(options.max??'')}" step="${E(options.step??'any')}"`:'';
      return `<div class="form-group${full}">${labelHtml}<input id="field-${E(key)}" name="${E(key)}" type="${type==='number'?'number':'text'}" value="${E(val)}" ${required?'required':''} ${attrs}></div>`;
    }
    function initializeMap(){
      if(selected!=='locations')return;
      if(!window.L){U.showMessage(formError,'Không tải được Leaflet; bạn vẫn có thể nhập tọa độ bằng tay.','warning');return;}
      if(miniMap){miniMap.remove();miniMap=null;miniMarker=null;}
      const bounds=[[0,0],[U.config.MAP_HEIGHT,U.config.MAP_WIDTH]];
      miniMap=L.map('admin-map',{crs:L.CRS.Simple,minZoom:-2,maxZoom:3,zoomSnap:.25});
      L.imageOverlay('assets/so_do_truong.jpg',bounds,{alt:'Sơ đồ minh họa để chọn tọa độ'}).addTo(miniMap);miniMap.fitBounds(bounds);
      function syncMarker(){
        const x=form.elements.coord_x.value,y=form.elements.coord_y.value,xy=U.mapCoordsToLatLng(x,y);
        if(!xy){if(miniMarker){miniMap.removeLayer(miniMarker);miniMarker=null;}return;}
        if(!miniMarker)miniMarker=L.marker(xy,{draggable:false}).addTo(miniMap);else miniMarker.setLatLng(xy);
      }
      miniMap.on('click',event=>{const coords=U.latLngToMapCoords(event.latlng.lat,event.latlng.lng);if(!coords)return;form.elements.coord_x.value=coords.coord_x;form.elements.coord_y.value=coords.coord_y;syncMarker();});
      form.elements.coord_x.addEventListener('input',syncMarker);form.elements.coord_y.addEventListener('input',syncMarker);
      syncMarker();setTimeout(()=>miniMap?.invalidateSize(),100);
    }
    function openForm(row){
      editing=row||null;formError.hidden=true;
      document.getElementById('admin-dialog-title').textContent=`${row?'Sửa':'Thêm'} ${schemas[selected].label.toLowerCase()}`;
      fields.innerHTML=schemas[selected].fields.map(f=>fieldHtml(f,row)).join('');
      mapArea.hidden=selected!=='locations';dialog.showModal();
      if(selected==='locations')setTimeout(initializeMap,0);
    }
    function closeForm(){if(miniMap){miniMap.remove();miniMap=null;miniMarker=null;}dialog.close();}
    tabs.addEventListener('click',event=>{const b=event.target.closest('[data-tab]');if(!b||!schemas[b.dataset.tab])return;selected=b.dataset.tab;renderTable();});
    document.getElementById('admin-add').addEventListener('click',()=>openForm(null));
    document.getElementById('admin-close').addEventListener('click',closeForm);
    document.getElementById('admin-cancel').addEventListener('click',closeForm);
    dialog.addEventListener('close',()=>{if(miniMap){miniMap.remove();miniMap=null;miniMarker=null;}});
    body.addEventListener('click',async event=>{
      const edit=event.target.closest('[data-edit]'), remove=event.target.closest('[data-delete]');
      if(edit){const row=cache[selected].find(x=>String(x.id)===edit.dataset.edit);if(row)openForm(row);return;}
      if(!remove)return;
      const row=cache[selected].find(x=>String(x.id)===remove.dataset.delete);if(!row)return;
      const detail=['procedures','procedure_steps','departments','locations'].includes(selected)?' Thao tác này có thể ảnh hưởng đến các bước, tiến trình hoặc bản ghi liên quan theo ràng buộc CSDL.':'';
      if(!window.confirm(`Xóa bản ghi này?${detail}`))return;
      remove.disabled=true;
      try{
        const {data,error}=await U.client.from(selected).delete().eq('id',row.id).select('id');
        if(error)throw error;if(!data?.length)throw new Error('Không có bản ghi nào được xóa; kiểm tra quyền hoặc dữ liệu.');
        await loadAll();renderTable();U.showMessage(errorBox,'Đã xóa bản ghi. Ảnh trong thư mục uploads không tự động bị xóa.','success');
      }catch(error){UI.error(errorBox,error);remove.disabled=false;}
    });
    form.addEventListener('submit',async event=>{
      event.preventDefault();if(!form.reportValidity())return;
      save.disabled=true;formError.hidden=true;
      try{
        const payload={};
        for(const [key,label,type,required,options={}] of schemas[selected].fields){
          const element=form.elements[key], value=String(element.value||'').trim();
          if(type==='image'){
            const file=document.getElementById(`file-${key}`).files[0];
            if(file)payload[key]=(await U.uploadImage(file,options.folder)).publicUrl;
            else {if(required&&!value)throw new Error(`Vui lòng chọn ${label.toLowerCase()} hoặc nhập URL.`);payload[key]=value||null;}
            if(payload[key]&&U.safeImageUrl(payload[key])===U.config.DEFAULT_IMAGE)throw new Error('URL ảnh không hợp lệ.');
          }else if(type==='number'){
            if(value===''){if(required)throw new Error(`Vui lòng nhập ${label.toLowerCase()}.`);payload[key]=null;}
            else {const n=Number(value);if(!Number.isFinite(n))throw new Error(`${label} không hợp lệ.`);payload[key]=n;}
          }else if(type==='documents')payload[key]=value?value.split(/\r?\n/).map(x=>x.trim()).filter(Boolean):[];
          else {if(required&&!value)throw new Error(`Vui lòng nhập ${label.toLowerCase()}.`);payload[key]=value||null;}
        }
        let query=editing?U.client.from(selected).update(payload).eq('id',editing.id):U.client.from(selected).insert(payload);
        const {data,error}=await query.select('id');
        if(error)throw error;if(!data?.length)throw new Error('Không lưu được bản ghi; hãy kiểm tra quyền.');
        closeForm();await loadAll();renderTable();U.showMessage(errorBox,'Đã lưu thay đổi.','success');
      }catch(error){U.showMessage(formError,`Không thể lưu: ${error.message}`,'error');}
      finally{save.disabled=false;}
    });
    await loadAll();document.getElementById('admin-app').hidden=false;renderTable();
  }catch(error){UI.error(errorBox,error);}
}());
