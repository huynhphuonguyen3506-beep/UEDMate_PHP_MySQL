/* Biểu mẫu đăng nhập / đăng ký bằng PHP và MySQL. */
(function () {
  'use strict';
  const U=window.UEDMate, message=document.getElementById('auth-message');
  if (!U?.auth) { if(message){message.hidden=false;message.className='alert alert-error';message.textContent='Không tải được kết nối PHP. Hãy kiểm tra Apache và tải lại trang.';} return; }
  const login=document.getElementById('login-form');
  const register=document.getElementById('register-form');
  async function submit(form,handler) {
    if(!form.reportValidity()) return;
    const button=form.querySelector('button[type="submit"]');
    button.disabled=true; U.showMessage(message,'Đang xử lý…','info');
    try { await handler(new FormData(form)); }
    catch(error) { U.showMessage(message,U.auth.friendlyAuthError(error),'error'); }
    finally { button.disabled=false; }
  }
  login?.addEventListener('submit',event=>{
    event.preventDefault();
    submit(login,async data=>{
      const result=await U.auth.signIn({email:data.get('email'),password:data.get('password')});
      U.auth.redirectAfterLogin(result.profile);
    });
  });
  register?.addEventListener('submit',event=>{
    event.preventDefault();
    submit(register,async data=>{
      if(data.get('password')!==data.get('confirm')) throw new Error('Mật khẩu nhập lại chưa khớp.');
      const result=await U.auth.signUp({email:data.get('email'),password:data.get('password'),fullName:data.get('full_name'),faculty:data.get('faculty'),courseYear:data.get('course_year')});
      if(result.session && result.user) {
        const profile=await U.auth.getProfile(result.user.id);
        U.auth.redirectAfterLogin(profile,'dashboard.html');
      } else {
        register.reset();
        U.showMessage(message,'Đã tạo tài khoản. Vui lòng đăng nhập để tiếp tục.','success');
      }
    });
  });
}());
