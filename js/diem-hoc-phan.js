/* Điểm bộ phận 20%, giữa kỳ 30%, thi kết thúc 50%. */
(function(root,factory){
  'use strict';
  const api=factory();
  if(typeof module==='object'&&module.exports)module.exports=api;
  if(root&&root.document)root.UEDCourseGrade=api;
})(typeof globalThis!=='undefined'?globalThis:this,function(){
  'use strict';
  const fields=['part1','part2','midterm','final'];
  function readScore(raw){
    const str=String(raw??'').trim();
    if(!str)return {empty:true};
    if(!/^(?:\d+(?:[.,]\d*)?|[.,]\d+)$/.test(str))return {error:true};
    const n=Number(str.replace(',','.'));
    if(!Number.isFinite(n)||n<0||n>10)return {error:true};
    return {value:n};
  }
  function calculate(input){
    input=input||{};
    const s={};for(const name of fields)s[name]=readScore(input[name]);
    if(fields.some(name=>s[name].error))return {ok:false,error:'Điểm phải là số từ 0 đến 10.'};
    const parts=['part1','part2'].filter(name=>!s[name].empty).map(name=>s[name].value);
    if(!parts.length)return {ok:false,error:'Nhập ít nhất một điểm bộ phận.'};
    if(s.midterm.empty||s.final.empty)return {ok:false,error:'Nhập điểm giữa kỳ và điểm thi kết thúc.'};
    const regular=parts.reduce((sum,n)=>sum+n,0)/parts.length;
    const exact=regular*.2+s.midterm.value*.3+s.final.value*.5;
    return {ok:true,score:Math.round(exact*10+1e-8)/10,exact,partCount:parts.length,regular};
  }
  return {calculate};
});
