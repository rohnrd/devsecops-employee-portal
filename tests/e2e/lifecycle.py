"""Real HTTP lifecycle against a running lab; always cleans up its synthetic record."""
import json,os,urllib.request,urllib.error,uuid
base=os.getenv('BASE_URL','http://127.0.0.1:8080')
def request(path,method='GET',data=None,status=200):
 req=urllib.request.Request(base+path,data=json.dumps(data).encode() if data is not None else None,method=method,headers={'Content-Type':'application/json'})
 try:
  with urllib.request.urlopen(req,timeout=15) as r:
   assert r.status==status,(r.status,status)
   body=r.read();return json.loads(body) if body else None
 except urllib.error.HTTPError as e:
  assert e.code==status,(e.code,status,e.read());return None
employee={'firstName':'Lifecycle','lastName':'Synthetic','email':str(uuid.uuid4())+'@example.test','department':'QA','salary':12345.67,'hireDate':'2024-01-01'}
id=None
try:
 created=request('/api/employees','POST',employee,201);id=created['id']
 assert request('/api/employees/'+str(id))['email']==employee['email']
 request('/api/employees','POST',employee,409)
 request('/api/employees','POST',{**employee,'id':id},400)
 request('/api/employees','POST',{**employee,'salary':-1},400)
 employee['firstName']='Updated'
 request('/api/employees/'+str(id),'PUT',employee)
 assert request('/api/employees/'+str(id))['firstName']=='Updated'
 request('/api/employees/'+str(id),'DELETE',status=204)
 request('/api/employees/'+str(id),status=404);id=None
 request('/api/employees/-1',status=400)
 for path in ['/','/js/app.js','/css/app.css','/assets/bootstrap.min.css','/v3/api-docs','/swagger-ui/index.html','/actuator/prometheus']:
  with urllib.request.urlopen(base+path,timeout=15) as response: assert response.status==200
 print('PASS: CRUD, duplicate rejection, validation, missing record, assets, OpenAPI and metrics')
finally:
 if id is not None: request('/api/employees/'+str(id),'DELETE',status=204)
