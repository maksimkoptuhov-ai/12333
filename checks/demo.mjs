import {PGlite} from '../vendor/index.js';
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const read=f=>readFileSync(new URL('../'+f,import.meta.url),'utf8');
const db=new PGlite();
await db.waitReady;
for(const f of ['02_schema','03_seed','07_indexes'])await db.exec(read('sql/'+f+'.sql'));
async function call(name,data){
 const r=await db.query(read('actions/'+name+'.sql'),data?[JSON.stringify(data)]:[]);
 return r.rows[0]?.result
}
const check=(v,w,title)=>{assert.deepEqual(v,w); console.log('OK', title,v)};
check((await call('catalog')).bike.length,49,'free');
check((await call('queue')).length,66,'jobs');
const params={bike:7,agent:1,qty:1,service:1};
const id=await call('create',params);
check(id,67,'new job');
await assert.rejects(call('create',params),{code:'23505'});
console.log('OK duplicate refused');
await call('advance',{id,next:'progress'});
await call('add',{id,service:1});
check((await call('queue'))[0].total,800,'charge');
await call('advance',{id,next:'closed'});
check(await call('add',{id,service:1}),undefined,'closed');
check((await call('catalog')).bike.length,49,'free again');
const n=await call('create',{...params,service:2,qty:2});
check((await call('queue'))[0].total,700,'two units');
await call('advance',{id:n,next:'void'});
check((await call('queue'))[0].total,700,'cancelled');
await db.exec(read('sql/06_benchmark_data.sql'));
for(const q of JSON.parse(read('assets/queries.json'))){
 const r=await db.query(q.sql);console.log(q.id,r.rows.length)
}
await db.close();

