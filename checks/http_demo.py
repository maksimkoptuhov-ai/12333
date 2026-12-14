"""Run on a separate fresh test copy only. Creates and closes one order."""
import json,sys,urllib.request
def call(name,**body):
    req=urllib.request.Request('http://127.0.0.1:'+sys.argv[1]+'/rpc/'+name,json.dumps(body).encode(),{'Content-Type':'application/json'})
    with urllib.request.urlopen(req) as r:
        return json.load(r)['value']
print('catalog',list(call('catalog')))
print('before',len(call('queue')))
key=call('create',bike=7,agent=1,service=1,qty=1)
print('created',key)
for op,args in [('advance',dict(next='progress')),('add',dict(service=2)),('advance',dict(next='closed'))]:
    assert call(op,id=key,**args)==key
    row=next(x for x in call('queue') if x['job_id']==key)
    print(op,row['state'],row['items'],row['total'])
assert row['total']==750 and row['finished']
print('after',len(call('queue')))
