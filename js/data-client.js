/* UEDMate: giao tiếp API PHP cùng các tiện ích giao diện. Không có khóa bí mật ở đây. */
(function () {
  'use strict';
  const MAP_WIDTH=1200, MAP_HEIGHT=800, DEFAULT_IMAGE='assets/placeholder.svg';
  async function request(url, options={}) {
    try {
      const response=await fetch(url,{credentials:'same-origin',cache:'no-store',...options});
      let json;
      try { json=await response.json(); }
      catch (_) { return {data:null,error:Object.assign(new Error('Máy chủ không trả về JSON. Hãy chạy bằng Apache của XAMPP và kiểm tra PHP.'),{status:response.status})}; }
      if(!response.ok||json.error){
        const error=Object.assign(new Error(json.error?.message||'Không thể kết nối máy chủ.'),{status:response.status,code:json.error?.code||''});
        return {data:null,error};
      }
      return {data:json.data,error:null};
    }catch(_){return {data:null,error:new Error('Không kết nối được máy chủ. Hãy kiểm tra Apache và đường dẫn website.')};}
  }
  async function csrf() {
    const result=await request('api/auth.php?action=csrf');
    if(result.error)throw result.error;
    if(!result.data?.csrf_token)throw new Error('Không tạo được mã bảo vệ phiên.');
    return result.data.csrf_token;
  }
  async function postJson(url,payload){
    try {
      const token=await csrf();
      return request(url,{method:'POST',headers:{'Content-Type':'application/json','X-CSRF-Token':token},body:JSON.stringify(payload)});
    }catch(error){return {data:null,error};}
  }
  class Query {
    constructor(table){this.table=table;this.action='select';this.filters=[];this.payload={};}
    select(){return this;}
    eq(column,value){this.filters.push([column,value]);return this;}
    insert(payload){this.action='insert';this.payload=payload;return this;}
    update(payload){this.action='update';this.payload=payload;return this;}
    delete(){this.action='delete';return this;}
    upsert(payload){this.action='upsert';this.payload=payload;return this;}
    async run(){
      if(this.action==='select'){
        const result=await request(`api/data.php?table=${encodeURIComponent(this.table)}`);
        if(result.error)return result;
        if(!Array.isArray(result.data))return {data:null,error:new Error('Dữ liệu máy chủ không hợp lệ.')};
        // Chỉ lọc để hiển thị; PHP luôn tự kiểm tra quyền đối với dữ liệu riêng.
        return {data:result.data.filter(row=>this.filters.every(([column,value])=>String(row[column])===String(value))),error:null};
      }
      const id=this.filters.find(([column])=>column==='id')?.[1];
      return postJson('api/data.php',{action:this.action,table:this.table,payload:this.payload,id});
    }
    then(resolve,reject){return this.run().then(resolve,reject);}
    async maybeSingle(){const result=await this.run();return {data:result.data?.[0]||null,error:result.error};}
  }
  const client={
    from(table){return new Query(table);},
    auth:{
      getSession(){return request('api/auth.php?action=session');},
      async getUser(){const result=await request('api/auth.php?action=session');return {data:result.data?{user:result.data.user}:null,error:result.error};},
      signInWithPassword({email,password}){return postJson('api/auth.php',{action:'login',email,password});},
      signUp({email,password,data}){return postJson('api/auth.php',{action:'register',email,password,...data});},
      signOut(){return postJson('api/auth.php',{action:'logout'});},
      onAuthStateChange(){return {data:{subscription:{unsubscribe(){}}}};}
    }
  };
  function escapeHtml(value){const entities={'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'};return String(value??'').replace(/[&<>"']/g,c=>entities[c]);}
  function safeImageUrl(value){
    if(typeof value!=='string'||!value.trim())return DEFAULT_IMAGE;
    try{const parsed=new URL(value.trim(),window.location.href);return parsed.protocol==='http:'||parsed.protocol==='https:'?parsed.href:DEFAULT_IMAGE;}catch(_){return DEFAULT_IMAGE;}
  }
  function setImageFallback(image){if(!image)return;image.addEventListener('error',function onError(){image.removeEventListener('error',onError);image.src=DEFAULT_IMAGE;});}
  function mapCoordsToLatLng(x,y){if(x===null||x===''||y===null||y===''||x===undefined||y===undefined)return null;const px=Number(x),py=Number(y);if(!Number.isFinite(px)||!Number.isFinite(py)||px<0||px>MAP_WIDTH||py<0||py>MAP_HEIGHT)return null;return [MAP_HEIGHT-py,px];}
  function latLngToMapCoords(lat,lng){const a=Number(lat),b=Number(lng);if(!Number.isFinite(a)||!Number.isFinite(b))return null;const x=Math.round(b),y=Math.round(MAP_HEIGHT-a);return x<0||x>MAP_WIDTH||y<0||y>MAP_HEIGHT?null:{coord_x:x,coord_y:y};}
  function formatCurrency(value){if(value===null||value===undefined||value==='')return 'Chưa cập nhật';const n=Number(value);return !Number.isFinite(n)||n<0?'Chưa cập nhật':new Intl.NumberFormat('vi-VN',{style:'currency',currency:'VND',maximumFractionDigits:0}).format(n);}
  function showMessage(element,message,type='info'){if(!element)return;const safe=['info','success','warning','error'].includes(type)?type:'info';element.className=`alert alert-${safe}`;element.textContent=String(message??'');element.hidden=!message;element.setAttribute('role',safe==='error'?'alert':'status');}
  function debounce(callback,wait=250){let timer;return function(...args){clearTimeout(timer);timer=setTimeout(()=>callback.apply(this,args),wait);};}
  async function uploadImage(file,folder='departments'){
    const folders=['locations','departments','procedures','steps','dormitories'];
    if(!folders.includes(folder))throw new Error('Nhóm ảnh không hợp lệ.');
    if(!file||!['image/jpeg','image/png','image/webp','image/gif'].includes(file.type))throw new Error('Chọn ảnh JPG, PNG, WebP hoặc GIF.');
    if(!file.size||file.size>5*1024*1024)throw new Error('Ảnh phải có dung lượng lớn hơn 0 và tối đa 5 MB.');
    const token=await csrf(), form=new FormData();form.append('image',file);
    const result=await request('api/upload.php',{method:'POST',headers:{'X-CSRF-Token':token},body:form});
    if(result.error)throw result.error;
    return result.data;
  }
  window.UEDMate=Object.assign(window.UEDMate||{},{client,config:Object.freeze({MAP_WIDTH,MAP_HEIGHT,DEFAULT_IMAGE}),escapeHtml,safeImageUrl,setImageFallback,mapCoordsToLatLng,latLngToMapCoords,formatCurrency,showMessage,debounce,uploadImage});
}());
