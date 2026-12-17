/* Tính GPA: mỗi học phần và các điểm thành phần nằm trên cùng một hàng. */
(function(){
  'use strict';
  const U=window.UEDMate;
  const E=U?.escapeHtml||function(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));};
  const STORAGE='uedmate.gpa.v1';
  const table=document.getElementById('courses');
  const termSelect=document.getElementById('semester');
  const message=document.getElementById('gpa-message');
  const points={'A+':4,'A':4,'B+':3.5,'B':3,'C+':2.5,'C':2,'D+':1.5,'D':1,'F':0};
  const componentFields=['part1','part2','midterm','final'];
  const standardSemesters=Array.from({length:12},(_,i)=>`Học kỳ ${i+1}`);
  const makeId=()=>globalThis.crypto?.randomUUID?.()||`r${Date.now()}${Math.random().toString(36).slice(2)}`;
  const newCourse=()=>({id:makeId(),name:'',semester:'Học kỳ 1',credits:'',mode:'number',score:'',include:true});

  function savedComponents(value){
    if(!value||typeof value!=='object'||Array.isArray(value))return undefined;
    return Object.fromEntries(componentFields.map(key=>[key,String(value[key]??'').slice(0,50)]));
  }
  let saved;
  try{saved=JSON.parse(localStorage.getItem(STORAGE)||'null');}catch(_){saved=null;}
  let courses=Array.isArray(saved?.courses)?saved.courses.filter(c=>c&&typeof c==='object').map(c=>({
    ...c,
    id:String(c.id||makeId()),name:String(c.name||''),semester:String(c.semester||'Học kỳ 1'),credits:String(c.credits??''),
    mode:c.mode==='letter'?'letter':'number',score:String(c.score??''),include:c.include!==false,component_scores:savedComponents(c.component_scores),
    component_started:c.component_started===true
  })):[];
  if(!courses.length)courses=[newCourse()];
  let selected=typeof saved?.selected==='string'?saved.selected:'Học kỳ 1';

  function persist(){
    try{localStorage.setItem(STORAGE,JSON.stringify({courses,selected}));}
    catch(_){if(message){message.hidden=false;message.className='alert alert-warning';message.textContent='Trình duyệt không lưu được dữ liệu. Hãy kiểm tra quyền lưu trữ hoặc chế độ riêng tư.';}}
  }
  function fromNumber(raw){
    if(String(raw).trim()==='')return null;
    const n=Number(raw);if(!Number.isFinite(n)||n<0||n>10)return null;
    const rounded=Math.round(n*10+1e-8)/10;
    const grade=rounded>=9.5?'A+':rounded>=8.5?'A':rounded>=8?'B+':rounded>=7?'B':rounded>=6.5?'C+':rounded>=5.5?'C':rounded>=5?'D+':rounded>=4?'D':'F';
    return {grade,point:points[grade],rounded};
  }
  function componentResult(course){
    return window.UEDCourseGrade?.calculate?window.UEDCourseGrade.calculate(course.component_scores||{}):null;
  }
  function savedGrade(course){
    if(course.mode==='letter')return Object.hasOwn(points,course.score)?{grade:course.score,point:points[course.score],score10:null}:null;
    const result=fromNumber(course.score);
    return result?{...result,score10:result.rounded}:null;
  }
  function gradeFor(course){
    const detail=componentResult(course);
    const old=savedGrade(course);
    // Keep a previously entered final or letter grade until the user edits the component scores.
    if(!course.component_started&&old){
      if(detail?.ok&&course.mode==='number'&&Math.abs(old.score10-detail.score)<1e-8){
        return {...old,source:'components'};
      }
      return {...old,source:'saved'};
    }
    if(detail?.ok){
      const converted=fromNumber(detail.score);
      return converted?{...converted,score10:detail.score,source:'components'}:null;
    }
    return null;
  }
  function evaluate(course){
    const credit=Number(course.credits);
    if(!Number.isInteger(credit)||credit<=0||credit>50)return null;
    const result=gradeFor(course);
    return result?{...result,credits:credit,semester:course.semester.trim()||'Chưa phân kỳ',include:course.include}:null;
  }
  function rank(gpa){if(gpa==null)return 'Chưa có điểm';const rounded=Math.round(gpa*100+1e-8)/100;return rounded>=3.6?'Xuất sắc':rounded>=3.2?'Giỏi':rounded>=2.5?'Khá':rounded>=2?'Trung bình':rounded>=1?'Yếu':'Kém';}
  function average(items){const credits=items.reduce((n,r)=>n+r.credits,0);return credits?items.reduce((n,r)=>n+r.credits*r.point,0)/credits:null;}
  function updateSemesters(){
    const all=[...new Set(courses.map(c=>c.semester.trim()||'Chưa phân kỳ'))];
    if(!all.includes(selected))selected=all[0]||'Chưa phân kỳ';
    termSelect.innerHTML=all.map(s=>`<option value="${E(s)}">${E(s)}</option>`).join('');termSelect.value=selected;
  }
  function outputSelector(kind,id){return `[data-component-${kind}="${CSS.escape(id)}"]`;}
  function updateResults(){
    updateSemesters();
    const valid=courses.map(evaluate).filter(Boolean),term=valid.filter(r=>r.semester===selected),cumulative=valid.filter(r=>r.include&&r.grade!=='F');
    const termGpa=average(term),cumulativeGpa=average(cumulative),display=n=>n==null?'—':(Math.round(n*100+1e-8)/100).toFixed(2);
    document.getElementById('gpa-term').textContent=display(termGpa);document.getElementById('term-rank').textContent=rank(termGpa);
    document.getElementById('gpa-cumulative').textContent=display(cumulativeGpa);document.getElementById('cumulative-rank').textContent=rank(cumulativeGpa);
    document.getElementById('term-credits').textContent=term.filter(r=>r.grade!=='F').reduce((n,r)=>n+r.credits,0);
    document.getElementById('cumulative-credits').textContent=cumulative.reduce((n,r)=>n+r.credits,0);
    for(const course of courses){
      const output10=table.querySelector(outputSelector('10',course.id));
      const output4=table.querySelector(outputSelector('4',course.id));
      const status=table.querySelector(outputSelector('status',course.id));
      if(!output10||!output4||!status)continue;
      const result=componentResult(course),grade=gradeFor(course),parts=course.component_scores||{};
      output10.textContent=grade?.score10!=null?grade.score10.toFixed(1):'—';
      output4.textContent=grade?`${grade.point.toFixed(1)} (${grade.grade})`:'—';
      const hasInput=componentFields.some(key=>String(parts[key]??'').trim()!=='');
      if(grade?.source==='saved')status.textContent='Điểm đã lưu trước đây';
      else if(!result)status.textContent='Chưa tải được bộ tính điểm.';
      else if(!result.ok&&hasInput)status.textContent=result.error;
      else status.textContent='';
    }
    persist();
  }
  function semesterField(c){
    const current=String(c.semester||'Học kỳ 1');
    const options=standardSemesters.map(s=>`<option value="${E(s)}" ${current===s?'selected':''}>${E(s)}</option>`).join('');
    const savedOption=!standardSemesters.includes(current)?`<option value="${E(current)}" selected disabled>${E(current)} (dữ liệu cũ, chọn lại)</option>`:'';
    return `<label class="sr-only" for="semester-${E(c.id)}">Học kỳ</label><select id="semester-${E(c.id)}" data-field="semester">${savedOption}${options}</select>`;
  }
  function componentCell(course,key,label){
    const value=course.component_scores?.[key]??'';
    return `<td class="gpa-component-cell"><label class="sr-only" for="${key}-${E(course.id)}">${E(label)}</label><input id="${key}-${E(course.id)}" data-field="${key}" type="text" inputmode="decimal" value="${E(value)}" placeholder="0–10" autocomplete="off"></td>`;
  }
  function renderRows(){
    table.innerHTML=courses.map(c=>`<tr data-course="${E(c.id)}"><td><label class="sr-only" for="name-${E(c.id)}">Tên học phần</label><input id="name-${E(c.id)}" class="course-name" data-field="name" type="text" value="${E(c.name)}" placeholder="Tên học phần"></td><td>${semesterField(c)}</td><td class="gpa-credits-cell"><label class="sr-only" for="credits-${E(c.id)}">Số tín chỉ</label><input id="credits-${E(c.id)}" data-field="credits" type="number" min="1" max="50" step="1" value="${E(c.credits)}" placeholder="VD: 3"></td>${componentCell(c,'part1','Điểm bộ phận 1')}${componentCell(c,'part2','Điểm bộ phận 2')}${componentCell(c,'midterm','Điểm giữa kỳ')}${componentCell(c,'final','Điểm thi kết thúc')}<td class="gpa-result-cell"><output data-component-10="${E(c.id)}">—</output><small class="gpa-result-status" data-component-status="${E(c.id)}" role="status" aria-live="polite"></small></td><td class="gpa-result-cell"><output data-component-4="${E(c.id)}">—</output></td><td class="check-cell"><label class="sr-only" for="include-${E(c.id)}">Tính vào tích lũy</label><input class="course-check" id="include-${E(c.id)}" data-field="include" type="checkbox" ${c.include?'checked':''}></td><td><button type="button" class="btn btn-ghost btn-sm" data-delete-course aria-label="Xóa học phần">Xóa</button></td></tr>`).join('');
    updateResults();
  }
  function setComponent(course,field,value){
    course.component_scores={...(course.component_scores||{}),[field]:value};
    course.component_started=true;
    const result=componentResult(course);
    if(result?.ok){course.mode='number';course.score=result.score.toFixed(1);}
    updateResults();
  }
  table.addEventListener('input',event=>{
    const input=event.target.closest('[data-field]');if(!input||input.dataset.field==='semester')return;
    const row=input.closest('[data-course]'),course=row&&courses.find(c=>c.id===row.dataset.course);if(!course)return;
    const field=input.dataset.field;
    if(componentFields.includes(field)){setComponent(course,field,input.value);return;}
    if(!['name','credits','include'].includes(field))return;
    course[field]=field==='include'?input.checked:input.value;
    updateResults();
  });
  table.addEventListener('change',event=>{
    const input=event.target.closest('[data-field]');if(!input)return;
    const row=input.closest('[data-course]'),course=row&&courses.find(c=>c.id===row.dataset.course);if(!course)return;
    if(componentFields.includes(input.dataset.field)){setComponent(course,input.dataset.field,input.value);return;}
    if(input.dataset.field==='semester'){
      if(!standardSemesters.includes(input.value))return;
      const before=course.semester.trim()||'Chưa phân kỳ';course.semester=input.value;
      if(selected===before)selected=course.semester.trim()||'Chưa phân kỳ';renderRows();
    }else if(input.dataset.field==='include'){course.include=input.checked;updateResults();}
  });
  table.addEventListener('click',event=>{
    if(!event.target.closest('[data-delete-course]'))return;
    const id=event.target.closest('[data-course]').dataset.course;courses=courses.filter(c=>c.id!==id);if(!courses.length)courses=[newCourse()];renderRows();
  });
  document.getElementById('add-course').addEventListener('click',()=>{const c=newCourse();c.semester=standardSemesters.includes(selected)?selected:'Học kỳ 1';courses.push(c);renderRows();});
  termSelect.addEventListener('change',()=>{selected=termSelect.value;updateResults();});
  renderRows();
}());
