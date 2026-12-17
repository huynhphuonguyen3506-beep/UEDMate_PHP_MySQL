/* Xác thực bằng PHP session. Quyền luôn được PHP kiểm tra lại trong từng API. */
(function(){
  'use strict';
  const app=window.UEDMate;if(!app?.client)throw new Error('Cần nạp js/data-client.js trước auth.js.');
  const db=app.client;
  const SAFE_PAGES=new Set(['index.html','dashboard.html','lo-trinh.html','lo-trinh-muon.html','phong-ban.html','ban-do.html','ktx.html','so-tay.html','tinh-gpa.html','admin.html']);
  function emailOf(value){return String(value??'').trim().toLowerCase();}
  async function signUp({email,password,fullName,faculty='',courseYear=''}){
    const cleanEmail=emailOf(email),name=String(fullName??'').trim();
    if(!name)throw new Error('Vui lòng nhập họ và tên.');
    if(!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail))throw new Error('Email không hợp lệ.');
    if(typeof password!=='string'||password.length<8)throw new Error('Mật khẩu cần có ít nhất 8 ký tự.');
    const {data,error}=await db.auth.signUp({email:cleanEmail,password,data:{full_name:name,faculty:String(faculty).trim(),course_year:String(courseYear).trim()}});
    if(error)throw error;return data;
  }
  async function getProfile(userId){
    if(!userId)throw new Error('Không tìm thấy mã người dùng.');
    const {data,error}=await db.from('profiles').select('id,full_name,role,faculty,course_year').eq('id',userId).maybeSingle();
    if(error)throw error;if(!data)throw new Error('Không tìm thấy hồ sơ người dùng.');
    if(!['student','admin'].includes(data.role))throw new Error('Vai trò tài khoản không hợp lệ.');return data;
  }
  async function signIn({email,password}){
    if(!emailOf(email)||!password)throw new Error('Vui lòng nhập email và mật khẩu.');
    const {data,error}=await db.auth.signInWithPassword({email:emailOf(email),password});if(error)throw error;
    if(!data?.user)throw new Error('Không nhận được thông tin người dùng.');
    return {user:data.user,session:data.session,profile:await getProfile(data.user.id)};
  }
  async function signOut({redirect=true}={}){const {error}=await db.auth.signOut();if(error)throw error;if(redirect)window.location.assign('dang-nhap.html');}
  function safeNextPage(next,role='student'){
    const fallback=role==='admin'?'admin.html':'dashboard.html';if(typeof next!=='string'||!next)return fallback;
    try{const url=new URL(next,window.location.href),dir=new URL('.',window.location.href);if(url.origin!==dir.origin||!url.pathname.startsWith(dir.pathname))return fallback;const path=url.pathname.slice(dir.pathname.length);if(path.includes('/')||!SAFE_PAGES.has(path))return fallback;if(path==='admin.html'&&role!=='admin')return 'dashboard.html';return `${path}${url.search}${url.hash}`;}catch(_){return fallback;}
  }
  function redirectAfterLogin(profile,next){window.location.assign(safeNextPage(next??new URLSearchParams(window.location.search).get('next'),profile?.role));}
  async function requireAuth({admin=false}={}){
    const {data,error}=await db.auth.getSession();if(error)throw error;
    if(!data?.session?.user){const current=`${window.location.pathname.split('/').pop()}${window.location.search}`;window.location.replace(`dang-nhap.html?next=${encodeURIComponent(current)}`);return null;}
    const user=data.session.user,profile=await getProfile(user.id);
    if(admin&&profile.role!=='admin'){window.location.replace('dashboard.html');return null;}
    return {user,profile,session:data.session};
  }
  function onAuthChanged(callback){if(typeof callback!=='function')throw new TypeError('callback phải là hàm.');const {data}=db.auth.onAuthStateChange(callback);return()=>data.subscription.unsubscribe();}
  function friendlyAuthError(error){if(error?.code==='invalid_credentials')return 'Email hoặc mật khẩu không đúng.';if(error?.code==='email_exists')return 'Email này đã được đăng ký.';return error?.message||'Không thể hoàn tất yêu cầu.';}
  function setupMobileMenu(){const toggle=document.querySelector('[data-menu-toggle]'),menu=document.querySelector('[data-mobile-menu]');if(!toggle||!menu)return;toggle.setAttribute('aria-expanded',String(!menu.hidden));toggle.addEventListener('click',()=>{menu.hidden=!menu.hidden;toggle.setAttribute('aria-expanded',String(!menu.hidden));});menu.addEventListener('click',event=>{if(event.target.closest('a')){menu.hidden=true;toggle.setAttribute('aria-expanded','false');}});}
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',setupMobileMenu);else setupMobileMenu();
  app.auth=Object.freeze({signUp,signIn,signOut,getProfile,requireAuth,safeNextPage,redirectAfterLogin,onAuthChanged,friendlyAuthError});
}());
