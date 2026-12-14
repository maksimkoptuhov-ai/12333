const $=s=>document.querySelector(s), form=$('#intake'), state=$('#state');
let engine,mode,lookup,rows=[],filter='all',limit=10;
const labels={all:'Все',held:'Принят',progress:'В работе',closed:'Готов',void:'Отмена'};

async function file(path){const r=await fetch(path);if(!r.ok)throw Error(path);return r.text()}
const statements=new Map();
async function call(name,data={}){
 if(mode==='server'){const r=await fetch('/rpc/'+name,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)});const result=await r.json();if(!r.ok)throw Error(result.error);return result.value}
 if(!statements.has(name))statements.set(name,await file('actions/'+name+'.sql'));
 const sql=statements.get(name);return (await engine.query(sql,sql.includes('$1')?[JSON.stringify(data)]:[])).rows[0]?.result;
}

function el(tag,text,cls=''){
 const e=document.createElement(tag);e.className=cls;e.textContent=text;return e
}
function options(sel,values){sel.replaceChildren(...values.map(([id,title])=>new Option(title,id)))}
const rub=n=>n.toLocaleString('ru-RU')+' ₽';
function estimate(){
 const fee=key=>lookup[key]?.find(a=>a[0]===+form.elements[key].value)?.[2]||0;
 $('#owner').textContent=lookup.bike?.find(a=>a[0]===+form.bike.value)?.[2]||'Нет свободных велосипедов';
 $('#sum').textContent=rub(fee('service')*form.qty.value)
}
function render(){
 const term=$('#find').value.toLowerCase().trim();
 const list=rows.filter(r=>[r.model,r.rider,r.card,r.tag,'#'+r.job_id,r.agent].join(' ').toLowerCase().includes(term));
 $('#filters').replaceChildren();
 for(const [key,title] of Object.entries(labels)){
  const b=el('button',title+' '+list.filter(r=>key==='all'||r.state===key).length,key===filter?'active':'');
  b.onclick=()=>{filter=key;limit=10;render()};$('#filters').append(b)
 }
 const grid=$('#rows');grid.replaceChildren();
 const found=list.filter(r=>filter==='all'||r.state===filter);
 if(!found.length)grid.append(el('p','Записей нет. Измените поиск или фильтр.'));
 for(const r of found.slice(0,limit)){
  const card=el('article',''), top=el('div','','line'), actions=el('div','','actions');
  top.append(el('b','#'+r.job_id+'　'+r.model+' · '+r.tag),el('span',labels[r.state],'pill '+r.state));
  const price=el('div','','line');
  price.append(el('span',r.items),el('strong',rub(r.total)));
  card.append(top,el('p',r.card+' · '+r.rider+'　 /　'+r.agent),price);
  card.append(el('p','Приём '+r.opened+(r.finished?' · Завершён '+r.finished:r.due?' · Срок '+r.due:'')));
  function action(title,name,data,cls=''){
   const b=el('button',title,cls);
   b.onclick=()=>save(name,{id:r.job_id,...data()},'Обновлён заказ № '+r.job_id);
   actions.append(b)
  }
  if(['held','progress'].includes(r.state)){
   const held=r.state==='held';
   action(held?'В работу':'Завершить','advance',()=>({next:held?'progress':'closed'}));
   if(held)action('Отменить','advance',()=>({next:'void'}),'muted');
   const sel=el('select','');sel.setAttribute('aria-label','Дополнительная услуга');
   options(sel,lookup.service);actions.append(sel);
   action('+ Добавить','add',()=>({service:+sel.value}),'soft');card.append(actions)
  }
  grid.append(card)
 }
 $('#more').hidden=found.length<=limit
}
async function refresh(){
 lookup=await call('catalog');rows=await call('queue');
 for(const k of Object.keys(lookup)){
  const sel=form.elements[k],old=sel.value;
  options(sel,lookup[k]||[]);
  if([...sel.options].some(o=>o.value===old))sel.value=old
 }
 form.querySelector('button').disabled=!lookup.bike?.length;
 estimate();render()
}
let busy=false;
async function save(name,data,msg){
 if(busy)return;busy=true;
 try{
  const id=await call(name,data);
  if(!id)throw Error('Статус изменился. Обновите журнал.');
  if(name==='create'){$('#find').value='';filter='all';limit=10}
  await refresh();state.textContent=msg||'Создан заказ № '+id
 }catch(e){state.textContent='Операция недоступна. Проверьте статус и количество (до 10).';await refresh()}
 finally{busy=false}
}
form.oninput=estimate;
form.onsubmit=e=>{e.preventDefault();save('create',Object.fromEntries(new FormData(form)))};
$('#find').oninput=()=>{limit=10;render()};
$('#more').onclick=()=>{limit+=10;render()};
async function init(){mode=JSON.parse(await file('mode.json')).mode;
 if(mode==='browser'){const {PGlite}=await import('./vendor/index.js');engine=new PGlite();await engine.waitReady;for(const f of ['02_schema','03_seed','07_indexes'])await engine.exec(await file('sql/'+f+'.sql'))}

 await refresh();state.textContent=mode==='server'?'Рабочая база · изменения сохраняются':'Деморежим · перезагрузка сбросит изменения'
}
init().catch(e=>state.textContent=e.message);
